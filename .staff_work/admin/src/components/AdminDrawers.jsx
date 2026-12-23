import React, { useEffect, useRef, useState } from 'react';
import {
  fetchProtectedMediaBlobUrl,
  getAdminMedia,
  getAdminServices,
  getAdminStaff,
  getAdminStudios,
  getAdminVerifications,
} from '../api.js';
import { initials, titleCase } from '../adminConfig.js';
import { Icon, StatusPill } from './UiParts.jsx';

const HIDDEN_DETAIL_KEYS = new Set([
  'id',
  'password_hash',
  'bank_account_number_encrypted',
  'rawStatus',
  'rawMediaRole',
  'rawRole',
  'rawRoleDesignation',
  'rawSpecialty',
]);

const KYC_DOC_FIELDS = [
  ['pan_doc', 'panDocumentUrl', 'PAN Document'],
  ['gst_doc', 'gstDocumentUrl', 'GST Certificate'],
  ['entity_deed_doc', 'entityDeedDocumentUrl', 'Entity Deed / MOA'],
  ['shop_act_doc', 'shopActDocumentUrl', 'Shop Act License'],
  ['trade_license_doc', 'tradeLicenseDocumentUrl', 'Trade License'],
  ['bank_proof_doc', 'bankProofDocumentUrl', 'Bank Proof'],
  ['kyc_id_front', 'kycIdFrontUrl', 'KYC ID Front'],
  ['kyc_id_back', 'kycIdBackUrl', 'KYC ID Back'],
  ['owner_selfie', 'ownerSelfieUrl', 'Owner Selfie'],
];

const KYC_DOC_BY_FIELD = new Map(
  KYC_DOC_FIELDS.map(([canonicalKey, fieldKey, label]) => [
    fieldKey.replace(/[^a-z0-9]/gi, '').toLowerCase(),
    { canonicalKey, label },
  ]),
);

const DOCUMENT_KEY_ALIASES = new Map([
  ...KYC_DOC_FIELDS.flatMap(([canonicalKey, fieldKey]) => [
    [canonicalKey.toLowerCase(), canonicalKey],
    [fieldKey.toLowerCase(), canonicalKey],
    [fieldKey.replace(/[^a-z0-9]/gi, '').toLowerCase(), canonicalKey],
  ]),
  ['profile-cover', 'studio_cover'],
  ['cover', 'studio_cover'],
  ['imageasset', 'studio_cover'],
  ['studio_cover', 'studio_cover'],
  ['storefront', 'studio_storefront'],
  ['storefrontphotourl', 'studio_storefront'],
  ['studio_storefront', 'studio_storefront'],
]);

function normalizeDocumentKey(rawKey) {
  const value = String(rawKey || '').trim();
  if (!value) return '';
  if (value.startsWith('slider:')) return value;
  const direct = DOCUMENT_KEY_ALIASES.get(value.toLowerCase());
  if (direct) return direct;
  const compact = DOCUMENT_KEY_ALIASES.get(value.replace(/[^a-z0-9]/gi, '').toLowerCase());
  return compact || value;
}

const DOCUMENT_DECLINE_REASONS = [
  ['unreadable', 'Blurry or unreadable'],
  ['expired', 'Expired document'],
  ['mismatch', 'Details do not match the application'],
  ['incomplete', 'Missing pages or information'],
  ['invalid', 'Invalid or unsupported document'],
  ['other', 'Other'],
];

function normalizeDocumentStatus(value) {
  const status = String(value || '').trim().toLowerCase().replaceAll(' ', '_');
  if (['approved', 'verified', 'accepted'].includes(status)) return 'approved';
  if (['declined', 'rejected', 're_upload_requested', 'resubmit'].includes(status)) return 'declined';
  return '';
}

function getSavedDocumentDecision(document, ...records) {
  const directStatus = normalizeDocumentStatus(
    document.reviewStatus || document.review_status || document.decision || document.approvalStatus,
  );
  if (directStatus) {
    return {
      status: directStatus,
      reasonCode: document.reasonCode || document.declineReasonCode || '',
      note: document.reviewNote || document.declineNote || document.reason || '',
    };
  }

  const canonicalKey = normalizeDocumentKey(document.key);
  const candidateKeys = [document.key, canonicalKey, document.id, document.url].filter(Boolean);

  for (const record of records.filter(Boolean)) {
    const saved = record.documentReviews || record.documentReview || record.documentDecisions || {};
    let entry = null;
    if (Array.isArray(saved)) {
      entry = saved.find((item) => item && candidateKeys.includes(normalizeDocumentKey(item.key || item.documentKey || item.documentId)) || item?.url === document.url);
    } else {
      for (const candidate of candidateKeys) {
        if (saved[candidate]) {
          entry = saved[candidate];
          break;
        }
      }
      if (!entry) {
        const matchedKey = Object.keys(saved).find((k) => normalizeDocumentKey(k) === canonicalKey);
        if (matchedKey) entry = saved[matchedKey];
      }
    }
    const status = normalizeDocumentStatus(entry?.status || entry?.decision || entry);
    if (status) {
      return {
        status,
        reasonCode: entry?.reasonCode || entry?.declineReasonCode || '',
        note: entry?.note || entry?.reviewNote || '',
      };
    }
  }
  return null;
}

function getVersionHistory(document, ...records) {
  if (Array.isArray(document.versionHistory)) return document.versionHistory;
  if (Array.isArray(document.versions)) return document.versions;
  if (Array.isArray(document.previousVersions)) return document.previousVersions;
  const canonicalKey = normalizeDocumentKey(document.key);
  const candidateKeys = [document.key, canonicalKey, document.id, document.url].filter(Boolean);

  for (const record of records.filter(Boolean)) {
    const history = record.documentVersionHistory || record.documentVersions || {};
    if (Array.isArray(history)) {
      const found = history.find((item) => item && candidateKeys.includes(normalizeDocumentKey(item.key || item.documentKey || item.documentId)));
      if (Array.isArray(found?.versions)) return found.versions;
      continue;
    }
    for (const candidate of candidateKeys) {
      if (Array.isArray(history[candidate])) return history[candidate];
    }
    const matchedKey = Object.keys(history).find((k) => normalizeDocumentKey(k) === canonicalKey);
    if (matchedKey && Array.isArray(history[matchedKey])) {
      return history[matchedKey];
    }
  }
  return [];
}

function collectKycDocuments(records) {
  const attachments = [];
  const seenKeys = new Set();
  const attachmentFieldPattern = /(document|certificate|license|proof|kyc|selfie|pan|gst|deed|moa).*(url|uri|path|file)$/i;

  records.filter(Boolean).forEach((record) => {
    Object.entries(record).forEach(([key, value]) => {
      const normalizedKey = key.replace(/[^a-z0-9]/gi, '').toLowerCase();
      const meta = KYC_DOC_BY_FIELD.get(normalizedKey);
      const isAttachmentField = Boolean(meta) || attachmentFieldPattern.test(key);
      if (!isAttachmentField || typeof value !== 'string' || !value.trim()) return;
      if (!/^(https?:\/\/|data:|\/)/i.test(value) && !/\.(pdf|png|jpe?g|webp)(?:[?#]|$)/i.test(value)) return;
      const canonicalKey = meta ? meta.canonicalKey : normalizeDocumentKey(key);
      if (seenKeys.has(canonicalKey)) return;
      seenKeys.add(canonicalKey);
      attachments.push({
        key: canonicalKey,
        fieldKey: key,
        label: meta ? meta.label : formatSubmittedLabel(key.replace(/(url|uri|path|file)$/i, '')),
        url: value,
      });
    });

    ['documents', 'kycDocuments', 'businessDocuments', 'attachments'].forEach((containerKey) => {
      const documents = record[containerKey];
      const rows = Array.isArray(documents) ? documents : documents && typeof documents === 'object' ? Object.values(documents) : [];
      rows.forEach((document, index) => {
        if (typeof document === 'string') {
          const fallbackKey = `${containerKey}-${index}`;
          if (!seenKeys.has(fallbackKey)) {
            seenKeys.add(fallbackKey);
            attachments.push({ key: fallbackKey, label: formatSubmittedLabel(containerKey), url: document });
          }
          return;
        }
        if (!document || typeof document !== 'object') return;
        const url = document.url || document.fileUrl || document.documentUrl || document.path || document.uri;
        const key = normalizeDocumentKey(document.documentKey || document.key || document.id || `${containerKey}-${index}`);
        if (typeof url !== 'string' || !url || seenKeys.has(key)) return;
        seenKeys.add(key);
        attachments.push({
          ...document,
          key,
          label: document.label || document.name || document.title || document.type || formatSubmittedLabel(containerKey),
          url,
        });
      });
    });
  });

  return attachments;
}

function DocumentVersionHistory({ label, versionHistory = [], onOpenVersion }) {
  if (!Array.isArray(versionHistory) || versionHistory.length === 0) return null;
  return (
    <details className="document-version-history">
      <summary>Version history ({versionHistory.length})</summary>
      <ol>
        {versionHistory.map((version, index) => {
          const timestamp = version.replacedAt || version.reviewedAt || version.createdAt || version.uploadedAt;
          const versionStatus = version.status || version.reviewStatus;
          const reasonText = version.reason || version.rejectionReason;
          const noteText = version.note || version.rejectionNote;
          return (
            <li key={version.id || version.version || `${version.url || version.fileUrl || index}`}>
              <div className="version-history-copy">
                <span>
                  <strong>{version.version ? `Version ${version.version}` : `Previous version ${versionHistory.length - index}`}</strong>
                  {versionStatus ? ` · ${titleCase(versionStatus)}` : ''}
                  {timestamp ? ` · ${new Date(timestamp).toLocaleString()}` : ''}
                </span>
                {reasonText && (
                  <small className="version-history-reason">
                    Reason: {reasonText}{noteText ? ` — ${noteText}` : ''}
                  </small>
                )}
              </div>
              {(version.url || version.fileUrl || version.documentUrl) && (
                <button
                  type="button"
                  className="text-action"
                  onClick={() => onOpenVersion(`${label} — v${version.version || versionHistory.length - index}`, version.url || version.fileUrl || version.documentUrl)}
                >
                  Open file
                </button>
              )}
            </li>
          );
        })}
      </ol>
    </details>
  );
}

function DocumentDecisionControls({ decision, onChange, disabled }) {
  const isDeclined = decision?.status === 'declined';
  const missingReason = isDeclined && !decision?.reasonCode;
  return (
    <div className="document-decision-controls">
      <div className="document-decision-buttons" role="group" aria-label="Document review decision">
        <button
          type="button"
          className={`button small-btn ${decision?.status === 'approved' ? 'button-good' : 'button-light'}`}
          aria-pressed={decision?.status === 'approved'}
          disabled={disabled}
          onClick={() => onChange({ status: 'approved', reasonCode: '', note: '' })}
        >
          ✓ Approve
        </button>
        <button
          type="button"
          className={`button small-btn ${isDeclined ? 'button-danger' : 'button-light'}`}
          aria-pressed={isDeclined}
          disabled={disabled}
          onClick={() => onChange({ status: 'declined', reasonCode: decision?.reasonCode || '', note: decision?.note || '' })}
        >
          Decline
        </button>
      </div>
      {isDeclined && (
        <div className="document-decline-fields">
          <label>
            Reason for re-upload *
            <select
              className={missingReason ? 'select-missing-reason' : undefined}
              value={decision.reasonCode || ''}
              onChange={(event) => onChange({ ...decision, reasonCode: event.target.value })}
              disabled={disabled}
              required
            >
              <option value="">Choose a rejection reason</option>
              {DOCUMENT_DECLINE_REASONS.map(([value, label]) => (
                <option value={value} key={value}>{label}</option>
              ))}
            </select>
          </label>
          {missingReason && <small className="field-validation-hint">Rejection reason is required when declining.</small>}
          <label>
            Custom note (optional)
            <textarea
              value={decision.note || ''}
              onChange={(event) => onChange({ ...decision, note: event.target.value })}
              placeholder="Add details to help the customer upload a replacement"
              rows={2}
              disabled={disabled}
            />
          </label>
        </div>
      )}
    </div>
  );
}

function formatSubmittedValue(value) {
  if (value === null || value === undefined || value === '') return 'Not provided';
  if (typeof value === 'boolean') return value ? 'Yes' : 'No';
  if (Array.isArray(value)) return value.length ? value.join(', ') : 'None';
  if (typeof value === 'object') return JSON.stringify(value);
  return String(value);
}

function formatSubmittedLabel(key) {
  return key.replace(/([A-Z])/g, ' $1').replaceAll('_', ' ').trim();
}

function StudioImageAttachment({
  token,
  label,
  url,
  metadata,
  decision,
  onDecisionChange,
  versionHistory = [],
  onOpenVersion,
  interactive = true,
  disabled,
}) {
  const [source, setSource] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    if (!url) return undefined;
    let cancelled = false;
    let objectUrl = null;
    setSource('');
    setError('');

    if (/^https?:\/\//i.test(url) && !url.includes('scope=kyc')) {
      setSource(url);
      return undefined;
    }
    if (/^data:image\//i.test(url)) {
      setSource(url);
      return undefined;
    }

    fetchProtectedMediaBlobUrl(token, url)
      .then((result) => {
        if (cancelled) {
          URL.revokeObjectURL(result.objectUrl);
          return;
        }
        objectUrl = result.objectUrl;
        setSource(objectUrl);
      })
      .catch((loadError) => {
        if (!cancelled) setError(loadError.message || 'Image preview unavailable.');
      });

    return () => {
      cancelled = true;
      if (objectUrl) URL.revokeObjectURL(objectUrl);
    };
  }, [token, url]);

  return (
    <article className={`studio-image-card document-review-card${decision?.status ? ` ${decision.status}` : ''}`}>
      <div className="studio-image-card-title">
        <strong>{label}</strong>
        {metadata ? <small>{metadata}</small> : null}
      </div>
      {decision?.status === 'approved' && <span className="document-review-badge approved">✓ Approved</span>}
      {decision?.status === 'declined' && <span className="document-review-badge declined">Re-upload requested</span>}
      {!decision?.status && <span className="document-review-badge pending">Pending review</span>}
      {source ? (
        <a href={source} target="_blank" rel="noreferrer">
          <img
            src={source}
            alt={label}
            onError={() => {
              setSource('');
              setError('Image preview unavailable.');
            }}
          />
        </a>
      ) : error ? (
        <p className="drawer-muted-note">{error}</p>
      ) : (
        <p className="drawer-muted-note">Loading image…</p>
      )}
      {interactive && (
        <DocumentDecisionControls decision={decision} onChange={onDecisionChange} disabled={disabled} />
      )}
      <DocumentVersionHistory label={label} versionHistory={versionHistory} onOpenVersion={onOpenVersion} />
    </article>
  );
}

export function DetailDrawer({
  active,
  record,
  token,
  onClose,
  onEdit,
  onAction,
  busy,
  embedded = false,
}) {
  const drawerRef = useRef(null);
  const docPreviewRef = useRef(null);
  const onCloseRef = useRef(onClose);
  const [reason, setReason] = useState(record?.rejectionReason || record?.cancelReason || '');
  const [rescheduleDate, setRescheduleDate] = useState(record?.dateLabel || 'Tomorrow');
  const [rescheduleSlot, setRescheduleSlot] = useState(record?.timeSlot || '4:00 PM');
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [docPreview, setDocPreview] = useState(null);
  const [docError, setDocError] = useState('');
  const [documentDecisions, setDocumentDecisions] = useState({});
  const [reloadTick, setReloadTick] = useState(0);
  const [verificationDetails, setVerificationDetails] = useState(null);
  const [verificationLoadError, setVerificationLoadError] = useState('');
  const [studioProfile, setStudioProfile] = useState(null);
  const [studioMedia, setStudioMedia] = useState([]);
  const [studioServices, setStudioServices] = useState([]);
  const [studioStaff, setStudioStaff] = useState([]);
  const [studioDetailsBusy, setStudioDetailsBusy] = useState(false);
  const [studioDetailsError, setStudioDetailsError] = useState('');

  useEffect(() => {
    onCloseRef.current = onClose;
  }, [onClose]);

  useEffect(() => {
    const drawer = drawerRef.current;
    if (!drawer) return undefined;

    const previousFocus = document.activeElement;
    drawer.focus();
    const handleKeyDown = (event) => {
      if (event.key === 'Escape') {
        event.preventDefault();
        onCloseRef.current();
        return;
      }
      if (event.key !== 'Tab' || embedded) return;

      const focusable = Array.from(
        drawer.querySelectorAll(
          'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])',
        ),
      ).filter((element) => element.getClientRects().length > 0);
      if (!focusable.length) {
        event.preventDefault();
        drawer.focus();
        return;
      }

      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (event.shiftKey && (document.activeElement === first || !drawer.contains(document.activeElement))) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && (document.activeElement === last || !drawer.contains(document.activeElement))) {
        event.preventDefault();
        first.focus();
      }
    };

    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('keydown', handleKeyDown);
      if (previousFocus?.isConnected) previousFocus.focus();
    };
  }, [active, record?.id, embedded]);

  useEffect(() => {
    setReason(record?.rejectionReason || record?.cancelReason || '');
    setRescheduleDate(record?.dateLabel || 'Tomorrow');
    setRescheduleSlot(record?.timeSlot || '4:00 PM');
    setDocumentDecisions({});
    setConfirmDelete(false);
    setDocError('');
    setDocPreview((prev) => {
      if (prev?.objectUrl) URL.revokeObjectURL(prev.objectUrl);
      return null;
    });
  }, [record?.id, active]);

  useEffect(() => {
    return () => {
      if (docPreview?.objectUrl) {
        URL.revokeObjectURL(docPreview.objectUrl);
      }
    };
  }, [docPreview]);

  useEffect(() => {
    const studioId = String(record?.studioId || record?.id || '');
    if (!['Verification', 'Studios'].includes(active) || !record || !token || !studioId) {
      setVerificationDetails(null);
      setVerificationLoadError('');
      setStudioProfile(null);
      setStudioMedia([]);
      setStudioServices([]);
      setStudioStaff([]);
      setStudioDetailsBusy(false);
      setStudioDetailsError('');
      return undefined;
    }

    let cancelled = false;
    setVerificationDetails(null);
    setVerificationLoadError('');
    setStudioProfile(null);
    setStudioMedia([]);
    setStudioServices([]);
    setStudioStaff([]);
    setStudioDetailsBusy(true);
    setStudioDetailsError('');

    getAdminVerifications(token, { id: studioId, limit: 1 })
      .then((rows) => {
        if (cancelled) return;
        setVerificationDetails(Array.isArray(rows) ? rows[0] || record : record);
      })
      .catch((error) => {
        if (!cancelled) {
          setVerificationLoadError(error.message || 'Unable to load the verification record.');
        }
      });

    Promise.allSettled([
      getAdminStudios(token, { id: studioId, limit: 1 }),
      getAdminMedia(token, { studioId, limit: 200 }),
      getAdminServices(token, { studioId, limit: 200 }),
      getAdminStaff(token, { studioId, limit: 200 }),
    ]).then((results) => {
      if (cancelled) return;
      const rowsAt = (index) =>
        results[index].status === 'fulfilled' && Array.isArray(results[index].value)
          ? results[index].value
          : [];
      const studioRows = rowsAt(0);
      setStudioProfile(studioRows[0] || null);
      setStudioMedia(rowsAt(1));
      setStudioServices(rowsAt(2));
      setStudioStaff(rowsAt(3));

      const failures = results
        .filter((result) => result.status === 'rejected')
        .map((result) => result.reason?.message || 'Unable to load a studio detail resource.');
      setStudioDetailsError(failures.join(' '));
    }).finally(() => {
      if (!cancelled) setStudioDetailsBusy(false);
    });

    return () => {
      cancelled = true;
    };
  }, [active, record?.id, record?.studioId, record?.updatedAt, record?.verificationStatus, reloadTick, token]);

  if (!record) return null;

  const detailsRecord = ['Verification', 'Studios'].includes(active) ? verificationDetails || record : record;
  const entries = Object.entries(detailsRecord).filter(
    ([key, value]) =>
      !HIDDEN_DETAIL_KEYS.has(key) &&
      !['documentReviews', 'documentVersionHistory'].includes(key) &&
      value !== '' &&
      value !== null &&
      value !== undefined,
  );
  const title = record.name || record.title || record.code || record.studioName || 'Record details';
  const isVerificationReview = active === 'Verification';

  const openProtectedDoc = async (label, url) => {
    setDocError('');
    try {
      if (url.includes('scope=kyc') || url.startsWith('/')) {
        const result = await fetchProtectedMediaBlobUrl(token, url);
        setDocPreview((prev) => {
          if (prev?.objectUrl) URL.revokeObjectURL(prev.objectUrl);
          return { label, ...result };
        });
        window.requestAnimationFrame(() =>
          docPreviewRef.current?.scrollIntoView({ behavior: 'smooth', block: 'nearest' }),
        );
      } else {
        window.open(url, '_blank', 'noopener,noreferrer');
      }
    } catch (error) {
      setDocError(error.message || 'Unable to load document.');
    }
  };

  const rawKycDocs = ['Verification', 'Studios'].includes(active)
    ? collectKycDocuments([detailsRecord, studioProfile])
    : [];
  const kycDocs = rawKycDocs.map((document) => ({
    ...document,
    versionHistory: getVersionHistory(document, detailsRecord, studioProfile),
  }));
  const studioProfileEntries = studioProfile
    ? Object.entries(studioProfile).filter(
        ([key, value]) =>
          !HIDDEN_DETAIL_KEYS.has(key) &&
          value !== '' &&
          value !== null &&
          value !== undefined,
      )
    : [];

  const studioImageCandidates = [
    studioProfile?.imageAsset
      ? { ...studioProfile, key: 'studio_cover', label: 'Studio cover image', url: studioProfile.imageAsset }
      : null,
    studioProfile?.storefrontPhotoUrl
      ? { ...studioProfile, key: 'studio_storefront', label: 'Storefront photo', url: studioProfile.storefrontPhotoUrl }
      : null,
    ...studioMedia
      .filter((item) => {
        const role = String(item.mediaRole || '').toLowerCase();
        if (role === 'cover' && studioProfile?.imageAsset) return false;
        if (role === 'storefront' && studioProfile?.storefrontPhotoUrl) return false;
        return true;
      })
      .map((item) => {
        const role = String(item.mediaRole || '').toLowerCase();
        const key = role === 'cover'
          ? 'studio_cover'
          : role === 'storefront'
            ? 'studio_storefront'
            : (item.id ? `slider:${item.id}` : `slider-${item.sortOrder}`);
        return {
          ...item,
          key,
          label: `${titleCase(item.mediaRole || 'image')}${item.categoryTag ? ` · ${item.categoryTag}` : ''}`,
          url: item.imageUrl,
          metadata: `Order ${item.sortOrder ?? 0}`,
        };
      }),
    ...[detailsRecord, studioProfile]
      .filter(Boolean)
      .flatMap((source, sourceIndex) =>
        Object.entries(source)
          .filter(
            ([key, value]) =>
              !['imageasset', 'storefrontphotourl'].includes(key.toLowerCase()) &&
              /image|photo|logo|cover|storefront/i.test(key) &&
              typeof value === 'string' &&
              value,
          )
          .map(([key, url]) => ({
            ...source,
            key: `profile-${sourceIndex}-${key}`,
            label: formatSubmittedLabel(key),
            url,
          })),
      ),
  ].filter(
    (item, index, items) => item && item.url && items.findIndex((candidate) => candidate?.key === item.key) === index,
  );
  const studioImageAttachments = studioImageCandidates.map((document) => ({
    ...document,
    versionHistory: getVersionHistory(document, detailsRecord, studioProfile),
  }));

  const reviewableDocuments = [...kycDocs, ...studioImageAttachments];
  const getEffectiveDecision = (document) =>
    documentDecisions[document.key] || getSavedDocumentDecision(document, detailsRecord, studioProfile, record);
  const effectiveDecisions = reviewableDocuments.map((document) => ({
    document,
    decision: getEffectiveDecision(document),
  }));
  const declinedDocuments = effectiveDecisions.filter(({ decision }) => decision?.status === 'declined');
  const declinedMissingReasonCount = declinedDocuments.filter(({ decision }) => !decision?.reasonCode).length;
  const approvedDocumentCount = effectiveDecisions.filter(({ decision }) => decision?.status === 'approved').length;
  const unreviewedCount = effectiveDecisions.filter(({ decision }) => !decision?.status).length;
  const allDocumentsReviewed = reviewableDocuments.length > 0 && unreviewedCount === 0;
  const allDocumentsApproved = allDocumentsReviewed && declinedDocuments.length === 0;
  const hasStagedDocumentDecision = Object.keys(documentDecisions).length > 0;
  const currentVerificationStatus = String(detailsRecord.verificationStatus || record.rawStatus || '').toLowerCase();
  const hasActionableReviewChange =
    hasStagedDocumentDecision ||
    (allDocumentsApproved && currentVerificationStatus !== 'verified');
  const finalizeLabel = declinedDocuments.length
    ? `Send Decision — ${declinedDocuments.length} Re-upload ${declinedDocuments.length === 1 ? 'Requested' : 'Requests'}`
    : allDocumentsApproved
      ? 'Approve Application'
      : 'Finalize Review';
  const headerStatusLabel = detailsRecord.verificationStatus
    ? titleCase(detailsRecord.verificationStatus)
    : record.status;

  const stageDocumentDecision = (key, decision) => {
    setDocumentDecisions((current) => ({ ...current, [key]: decision }));
  };

  const approveAllDocuments = () => {
    setDocumentDecisions((current) => ({
      ...current,
      ...Object.fromEntries(reviewableDocuments.map((document) => [document.key, { status: 'approved', reasonCode: '', note: '' }])),
    }));
  };

  const finalizeDocumentReview = async () => {
    if (!allDocumentsReviewed || !hasActionableReviewChange) return;
    if (declinedMissingReasonCount > 0) return;

    const decisions = effectiveDecisions.map(({ document, decision }) => {
      const reasonLabel = DOCUMENT_DECLINE_REASONS.find(([value]) => value === decision.reasonCode)?.[1] || '';
      return {
        key: document.key,
        label: document.label,
        status: decision.status,
        reasonCode: decision.status === 'declined' ? decision.reasonCode : '',
        reason: decision.status === 'declined' ? reasonLabel : '',
        note: decision.status === 'declined' ? (decision.note || '').trim() : '',
      };
    });
    const approvedLabels = decisions.filter((decision) => decision.status === 'approved').map((decision) => decision.label);
    const declinedItems = decisions.filter((decision) => decision.status === 'declined');
    const summaryLines = [
      approvedLabels.length ? `Approved documents: ${approvedLabels.join(', ')}` : '',
      ...declinedItems.map((decision) => `${decision.label}: ${decision.reason}${decision.note ? ` — ${decision.note}` : ''}`),
    ].filter(Boolean);
    const succeeded = await onAction('document-review-finalize', detailsRecord, {
      status: declinedItems.length ? 'rejected' : 'verified',
      reason: summaryLines.join('\n'),
      documentDecisions: decisions,
      notification: {
        title: declinedItems.length ? 'Re-upload Requested' : 'Application Approved',
        message: summaryLines.join('\n'),
      },
    });
    if (succeeded) {
      setDocumentDecisions({});
      setReloadTick((t) => t + 1);
    }
  };

  const previewUrl = record.imageUrl || record.imageAsset;
  const canInlinePreview =
    typeof previewUrl === 'string' &&
    (/^https?:\/\//i.test(previewUrl) || previewUrl.startsWith('data:image/'));

  const handleDeleteClick = () => {
    if (!confirmDelete) {
      setConfirmDelete(true);
      return;
    }
    onAction('delete', record);
  };

  return (
    <div
      className={
        embedded
          ? 'verification-review-embedded'
          : `drawer-backdrop${isVerificationReview ? ' verification-review-backdrop' : ''}`
      }
      onMouseDown={
        embedded
          ? undefined
          : (event) => {
              if (event.target === event.currentTarget) onClose();
            }
      }
    >
      <aside
        ref={drawerRef}
        className={`detail-drawer${isVerificationReview ? ' verification-review' : ''}`}
        role={embedded ? 'region' : 'dialog'}
        aria-modal={embedded ? undefined : 'true'}
        aria-labelledby="detail-drawer-title"
        tabIndex={-1}
      >
        {!embedded && (
          <div className="drawer-top">
            <span>{isVerificationReview ? 'MERCHANT VERIFICATION REVIEW' : `${active.toUpperCase()} RECORD`}</span>
            <button
              className="icon-button"
              onClick={onClose}
              aria-label={isVerificationReview ? 'Close verification review' : 'Close details'}
            >
              ×
            </button>
          </div>
        )}

        {isVerificationReview ? (
          <div className="verification-review-header">
            <div className="verification-review-header-left">
              <div className="drawer-avatar">{initials(title)}</div>
              <div className="verification-review-title-block">
                <div className="verification-review-title-row">
                  <h2 id="detail-drawer-title">{title}</h2>
                  {headerStatusLabel ? <StatusPill value={headerStatusLabel} /> : null}
                </div>
                <p>
                  {detailsRecord.merchantName ? `${detailsRecord.merchantName} · ` : ''}
                  {detailsRecord.merchantEmail ? `${detailsRecord.merchantEmail} · ` : ''}
                  {record.id}
                </p>
              </div>
            </div>
            <div className="verification-review-header-actions">
              <span className="review-progress-chip">
                {approvedDocumentCount}/{reviewableDocuments.length} approved
                {declinedDocuments.length > 0 ? ` · ${declinedDocuments.length} declined` : ''}
                {unreviewedCount > 0 ? ` · ${unreviewedCount} pending` : ''}
              </span>
              <button
                type="button"
                className="button button-good small-btn"
                disabled={busy || reviewableDocuments.length === 0 || allDocumentsApproved}
                onClick={approveAllDocuments}
              >
                ✓ Approve All
              </button>
              {embedded && (
                <button
                  type="button"
                  className="icon-button verification-review-close"
                  onClick={onClose}
                  aria-label="Close verification review"
                >
                  ×
                </button>
              )}
            </div>
          </div>
        ) : (
          <>
            <div className="drawer-identity">
              <div className="drawer-avatar">{initials(title)}</div>
              <div>
                <h2 id="detail-drawer-title">{title}</h2>
                <p>{record.id}</p>
              </div>
            </div>

            {record.status ? (
              <div className="drawer-status">
                <StatusPill value={record.status} />
              </div>
            ) : null}
          </>
        )}

        <div className="drawer-scroll-content">

        {canInlinePreview && (
          <div className="media-preview-box">
            <img src={previewUrl} alt={title} />
          </div>
        )}

        {['Verification', 'Studios'].includes(active) && (
          <>
            <div className={isVerificationReview ? 'verification-review-grid' : undefined}>
            <div className="drawer-section">
              <div className="drawer-section-title">Complete studio profile</div>
              {studioDetailsBusy && <p className="drawer-muted-note">Loading submitted profile details…</p>}
              {verificationLoadError && (
                <div className="inline-api-error">
                  Verification actions are unavailable until the KYC record loads. {verificationLoadError}
                </div>
              )}
              {studioDetailsError && (
                <div className="inline-api-error">
                  Some studio details could not be loaded. {studioDetailsError}
                </div>
              )}
              {studioProfileEntries.length > 0 ? (
                <div className="studio-info-list">
                  {studioProfileEntries.map(([key, value]) => (
                    <div className="detail-row" key={key}>
                      <span>{formatSubmittedLabel(key)}</span>
                      <strong>{formatSubmittedValue(value)}</strong>
                    </div>
                  ))}
                </div>
              ) : !studioDetailsBusy && !studioDetailsError ? (
                <p className="drawer-muted-note">No studio profile record was returned.</p>
              ) : null}
            </div>

            <div className="drawer-section">
              <div className="document-review-heading">
                <div className="drawer-section-title">Uploaded KYC & business documents</div>
              </div>
              {kycDocs.length === 0 ? (
                <p className="drawer-muted-note">No uploaded compliance documents were returned for this studio.</p>
              ) : (
                <div className="document-review-list">
                  {kycDocs.map((document) => {
                    const decision = getEffectiveDecision(document);
                    return (
                      <article
                        key={document.key}
                        className={`document-review-card${decision?.status ? ` ${decision.status}` : ''}`}
                      >
                        <div className="document-review-card-heading">
                          <strong>{document.label}</strong>
                          <button
                            type="button"
                            className="button button-light small-btn"
                            onClick={() => openProtectedDoc(document.label, document.url)}
                            disabled={busy}
                          >
                            View file <Icon name="arrow" />
                          </button>
                        </div>
                        {decision?.status === 'approved' && (
                          <span className="document-review-badge approved">✓ Approved</span>
                        )}
                        {decision?.status === 'declined' && (
                          <span className="document-review-badge declined">Re-upload requested</span>
                        )}
                        {!decision?.status && (
                          <span className="document-review-badge pending">Pending review</span>
                        )}
                        {isVerificationReview && (
                          <DocumentDecisionControls
                            decision={decision}
                            onChange={(nextDecision) => stageDocumentDecision(document.key, nextDecision)}
                            disabled={busy}
                          />
                        )}
                        <DocumentVersionHistory
                          label={document.label}
                          versionHistory={document.versionHistory}
                          onOpenVersion={openProtectedDoc}
                        />
                      </article>
                    );
                  })}
                </div>
              )}
              {docError && <div className="inline-api-error">{docError}</div>}
              {docPreview && (
                <div className="kyc-preview-card" ref={docPreviewRef}>
                  <div className="kyc-preview-head">
                    <strong>{docPreview.label}</strong>
                    <a href={docPreview.objectUrl} target="_blank" rel="noreferrer">
                      Open in new tab
                    </a>
                  </div>
                  {docPreview.contentType.includes('pdf') ? (
                    <iframe title={docPreview.label} src={docPreview.objectUrl} className="kyc-pdf-frame" />
                  ) : (
                    <img src={docPreview.objectUrl} alt={docPreview.label} className="kyc-img-frame" />
                  )}
                </div>
              )}
            </div>
            </div>

            <div className="drawer-section">
              <div className="drawer-section-title">Studio images and gallery</div>
              {studioImageAttachments.length > 0 ? (
                <div className="studio-image-grid">
                  {studioImageAttachments.map((item) => (
                    <StudioImageAttachment
                      key={item.key}
                      token={token}
                      label={item.label}
                      url={item.url}
                      metadata={item.metadata}
                      decision={getEffectiveDecision(item)}
                      onDecisionChange={(decision) => stageDocumentDecision(item.key, decision)}
                      versionHistory={item.versionHistory}
                      onOpenVersion={openProtectedDoc}
                      interactive={isVerificationReview}
                      disabled={busy}
                    />
                  ))}
                </div>
              ) : !studioDetailsBusy && !studioDetailsError ? (
                <p className="drawer-muted-note">No studio images have been uploaded.</p>
              ) : null}
            </div>

            <div className="drawer-section">
              <div className="drawer-section-title">Studio services</div>
              {studioServices.length > 0 ? (
                <div className="studio-related-records">
                  {studioServices.map((service) => (
                    <article className="studio-related-card" key={service.id}>
                      {Object.entries(service)
                        .filter(
                          ([key, value]) =>
                            !HIDDEN_DETAIL_KEYS.has(key) &&
                            value !== '' &&
                            value !== null &&
                            value !== undefined,
                        )
                        .map(([key, value]) => (
                          <div className="detail-row" key={key}>
                            <span>{formatSubmittedLabel(key)}</span>
                            <strong>{formatSubmittedValue(value)}</strong>
                          </div>
                        ))}
                    </article>
                  ))}
                </div>
              ) : !studioDetailsBusy && !studioDetailsError ? (
                <p className="drawer-muted-note">No services have been submitted for this studio.</p>
              ) : null}
            </div>

            <div className="drawer-section">
              <div className="drawer-section-title">Studio staff and team profiles</div>
              {studioStaff.length > 0 ? (
                <div className="studio-related-records">
                  {studioStaff.map((member) => (
                    <article className="studio-related-card" key={member.id}>
                      {Object.entries(member)
                        .filter(
                          ([key, value]) =>
                            !HIDDEN_DETAIL_KEYS.has(key) &&
                            value !== '' &&
                            value !== null &&
                            value !== undefined,
                        )
                        .map(([key, value]) => (
                          <div className="detail-row" key={key}>
                            <span>{formatSubmittedLabel(key)}</span>
                            <strong>{formatSubmittedValue(value)}</strong>
                          </div>
                        ))}
                    </article>
                  ))}
                </div>
              ) : !studioDetailsBusy && !studioDetailsError ? (
                <p className="drawer-muted-note">No staff profiles have been submitted for this studio.</p>
              ) : null}
            </div>

          </>
        )}

        <div className="detail-list">
          {entries.map(([key, value]) => (
            <div className="detail-row" key={key}>
              <span>{key.replace(/([A-Z])/g, ' $1').replaceAll('_', ' ')}</span>
              <strong>
                {Array.isArray(value)
                  ? value.join(', ')
                  : typeof value === 'object'
                    ? JSON.stringify(value)
                    : String(value)}
              </strong>
            </div>
          ))}
        </div>
        </div>

        <div className="drawer-footer">
          {active === 'Master catalog' ? (
            <div className="drawer-footnote">
              <Icon name="shield" /> Read-only master service catalog.
            </div>
          ) : active === 'OTP activity' ? (
            <div className="drawer-footnote">
              <Icon name="shield" /> Read-only masked OTP audit log. Codes are never returned.
            </div>
          ) : active === 'Registration OTPs' ? (
            <div className="drawer-footnote">
              <Icon name="key" /> Temporary admin OTP view while SMTP is unconfigured.
            </div>
          ) : (
            <div className="drawer-actions-stack">
              {active === 'Bookings' && (
                <>
                  <div className="action-row">
                    {record.rawStatus === 'upcoming' && (
                      <button
                        type="button"
                        className="button button-dark small-btn"
                        disabled={busy}
                        onClick={() => onAction('booking-start', record)}
                      >
                        Start session
                      </button>
                    )}
                    {['upcoming', 'live'].includes(record.rawStatus) && (
                      <button
                        type="button"
                        className="button button-good small-btn"
                        disabled={busy}
                        onClick={() => onAction('booking-end', record)}
                      >
                        Mark completed
                      </button>
                    )}
                    <button
                      type="button"
                      className="button button-light small-btn"
                      disabled={busy}
                      onClick={() => onEdit(record)}
                    >
                      Edit
                    </button>
                  </div>

                  {['upcoming', 'live'].includes(record.rawStatus) && (
                    <div className="inline-action-box">
                      <div className="inline-two-col">
                        <input
                          value={rescheduleDate}
                          onChange={(e) => setRescheduleDate(e.target.value)}
                          placeholder="Date label"
                          aria-label="Reschedule date"
                        />
                        <input
                          value={rescheduleSlot}
                          onChange={(e) => setRescheduleSlot(e.target.value)}
                          placeholder="Time slot"
                          aria-label="Reschedule slot"
                        />
                      </div>
                      <button
                        type="button"
                        className="button button-light small-btn"
                        disabled={busy}
                        onClick={() =>
                          onAction('booking-reschedule', record, {
                            dateLabel: rescheduleDate,
                            timeSlot: rescheduleSlot,
                          })
                        }
                      >
                        Reschedule appointment
                      </button>
                    </div>
                  )}

                  {record.rawStatus !== 'completed' && record.rawStatus !== 'cancelled' && (
                    <div className="inline-action-box">
                      <input
                        value={reason}
                        onChange={(e) => setReason(e.target.value)}
                        placeholder="Cancellation reason (optional)"
                        aria-label="Cancellation reason"
                      />
                      <button
                        type="button"
                        className="button button-danger small-btn"
                        disabled={busy}
                        onClick={() => onAction('booking-cancel', record, { reason })}
                      >
                        Cancel booking
                      </button>
                    </div>
                  )}
                </>
              )}

              {active === 'Studios' && (
                <div className="action-row">
                  <button
                    type="button"
                    className="button button-dark small-btn"
                    disabled={busy}
                    onClick={() => onAction('studio-toggle-bookings', record)}
                  >
                    {record.isAcceptingBookings ? 'Pause bookings' : 'Accept bookings'}
                  </button>
                  <button
                    type="button"
                    className="button button-good small-btn"
                    disabled={busy || Boolean(verificationLoadError) || !verificationDetails}
                    onClick={() => onAction('studio-toggle-verify', record)}
                  >
                    {record.isVerified ? 'Mark unverified' : 'Mark verified'}
                  </button>
                  <button
                    type="button"
                    className="button button-light small-btn"
                    disabled={busy}
                    onClick={() => onEdit(record)}
                  >
                    Edit
                  </button>
                </div>
              )}

              {active === 'Verification' && (
                <div className="document-review-finalize">
                  <div>
                    <strong>{approvedDocumentCount} approved · {declinedDocuments.length} re-upload requested{unreviewedCount > 0 ? ` · ${unreviewedCount} pending` : ''}</strong>
                    <small>
                      {reviewableDocuments.length === 0
                        ? 'No uploaded documents or studio photos found to review yet.'
                        : !allDocumentsReviewed
                          ? `Review all ${reviewableDocuments.length} uploaded items (${unreviewedCount} remaining) before finalizing.`
                          : declinedMissingReasonCount > 0
                            ? `Select a rejection reason for ${declinedMissingReasonCount} declined ${declinedMissingReasonCount === 1 ? 'item' : 'items'} to continue.`
                            : !hasActionableReviewChange
                              ? 'Toggle Approve or Decline on any document to stage changes locally.'
                              : 'Decisions are staged locally. Finalizing sends one consolidated notification and email.'}
                    </small>
                  </div>
                  <button
                    type="button"
                    className={`button ${declinedDocuments.length ? 'button-danger' : 'button-good'} document-finalize-button`}
                    disabled={
                      busy ||
                      Boolean(verificationLoadError) ||
                      !verificationDetails ||
                      reviewableDocuments.length === 0 ||
                      !allDocumentsReviewed ||
                      !hasActionableReviewChange ||
                      declinedMissingReasonCount > 0
                    }
                    onClick={finalizeDocumentReview}
                  >
                    {busy ? 'Submitting review…' : finalizeLabel}
                  </button>
                </div>
              )}

              {active === 'Payouts' && (
                <div className="action-row">
                  {['pending', 'processing', 'paid', 'failed', 'rejected'].map((st) => (
                    <button
                      key={st}
                      type="button"
                      className={
                        'button small-btn ' +
                        (record.rawStatus === st
                          ? 'button-dark'
                          : st === 'paid'
                            ? 'button-good'
                            : st === 'rejected' || st === 'failed'
                              ? 'button-danger'
                              : 'button-light')
                      }
                      disabled={busy || record.rawStatus === st}
                      onClick={() => onAction('payout-status', record, { status: st })}
                    >
                      {titleCase(st)}
                    </button>
                  ))}
                </div>
              )}

              {active === 'Services' && (
                <div className="action-row">
                  <button
                    type="button"
                    className="button button-dark small-btn"
                    disabled={busy}
                    onClick={() => onAction('service-toggle', record)}
                  >
                    {record.isActive ? 'Deactivate' : 'Activate'}
                  </button>
                  <button
                    type="button"
                    className="button button-light small-btn"
                    disabled={busy}
                    onClick={() => onEdit(record)}
                  >
                    Edit service
                  </button>
                </div>
              )}

              {active === 'Staff' && (
                <div className="action-row">
                  <button
                    type="button"
                    className="button button-dark small-btn"
                    disabled={busy}
                    onClick={() => onAction('staff-toggle', record)}
                  >
                    {record.isOnFloor ? 'Move off floor' : 'Put on floor'}
                  </button>
                  <button
                    type="button"
                    className="button button-good small-btn"
                    disabled={busy}
                    onClick={() => onAction('staff-verify', record)}
                  >
                    {record.isIdVerified && record.isSelfieVerified ? 'Unverify ID' : 'Verify ID + Selfie'}
                  </button>
                  <button
                    type="button"
                    className="button button-light small-btn"
                    disabled={busy}
                    onClick={() => onEdit(record)}
                  >
                    Edit
                  </button>
                </div>
              )}

              {['Consumers', 'Merchants', 'Memberships', 'Plans', 'Studio media'].includes(active) && (
                <div className="action-row">
                  <button
                    type="button"
                    className="button button-dark small-btn"
                    disabled={busy}
                    onClick={() => onEdit(record)}
                  >
                    Edit {active.toLowerCase()}
                  </button>
                </div>
              )}

              {active === 'Notifications' && !record.isRead && (
                <div className="action-row">
                  <button
                    type="button"
                    className="button button-dark small-btn"
                    disabled={busy}
                    onClick={() => onAction('notification-read', record)}
                  >
                    Mark as read
                  </button>
                </div>
              )}

              {!['Verification', 'Payouts', 'OTP activity', 'Registration OTPs'].includes(active) && (
                <div className="action-row delete-row">
                  <button
                    type="button"
                    className="button button-danger small-btn"
                    disabled={busy}
                    onClick={handleDeleteClick}
                  >
                    {confirmDelete ? 'Confirm permanent delete?' : 'Delete record'}
                  </button>
                  {confirmDelete && (
                    <button
                      type="button"
                      className="button button-light small-btn"
                      disabled={busy}
                      onClick={() => setConfirmDelete(false)}
                    >
                      Cancel
                    </button>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      </aside>
    </div>
  );
}

function getFormSpec(active, editingRecord, lookups) {
  const studiosOpts = (lookups.studios || []).map((s) => ({ value: s.id, label: s.name }));
  const merchantOpts = (lookups.merchants || []).map((m) => ({
    value: m.id,
    label: `${m.name || m.email} (${m.email || m.id})`,
  }));
  const consumerOpts = (lookups.consumers || []).map((c) => ({
    value: c.id,
    label: `${c.name || c.email} (${c.email || c.id})`,
  }));
  const planOpts = (lookups.plans || []).map((p) => ({
    value: p.id,
    label: `${p.name} (₹${p.monthlyPrice ?? 0}/mo)`,
  }));

  const isEdit = Boolean(editingRecord?.id);

  switch (active) {
    case 'Consumers':
      return {
        title: isEdit ? 'Edit consumer' : 'New consumer',
        fields: [
          { key: 'name', label: 'Full name', type: 'text', required: true },
          { key: 'email', label: 'Email', type: 'email', required: !isEdit },
          {
            key: 'password',
            label: isEdit ? 'Reset password (optional)' : 'Password',
            type: 'password',
            required: !isEdit,
            placeholder: isEdit ? 'Leave blank to keep current password' : 'Min 6 characters',
          },
          { key: 'phoneNumber', label: 'Phone number', type: 'text' },
          { key: 'city', label: 'City', type: 'text' },
          { key: 'location', label: 'Location label', type: 'text' },
          {
            key: 'gender',
            label: 'Gender',
            type: 'select',
            options: [
              { value: '', label: 'Unspecified' },
              { value: 'Male', label: 'Male' },
              { value: 'Female', label: 'Female' },
            ],
          },
          { key: 'age', label: 'Age', type: 'number' },
          { key: 'memberTierLabel', label: 'Tier label', type: 'text', defaultValue: 'Member' },
          { key: 'isOnboardingComplete', label: 'Onboarding complete', type: 'checkbox', defaultValue: true },
        ],
      };

    case 'Merchants':
      return {
        title: isEdit ? 'Edit merchant' : 'New merchant',
        fields: [
          { key: 'name', label: 'Full name', type: 'text', required: true },
          { key: 'email', label: 'Email', type: 'email', required: !isEdit },
          {
            key: 'password',
            label: isEdit ? 'Reset password (optional)' : 'Password',
            type: 'password',
            required: !isEdit,
            placeholder: isEdit ? 'Leave blank to keep current password' : 'Min 6 characters',
          },
          { key: 'phoneNumber', label: 'Phone number', type: 'text' },
          { key: 'city', label: 'City', type: 'text' },
          { key: 'location', label: 'Location label', type: 'text' },
          { key: 'savedPaymentMethod', label: 'Bank / payout mask', type: 'text' },
          { key: 'isOnboardingComplete', label: 'Onboarding complete', type: 'checkbox', defaultValue: true },
        ],
      };

    case 'Studios':
      return {
        title: isEdit ? 'Edit studio' : 'New studio',
        fields: [
          { key: 'name', label: 'Studio name', type: 'text', required: true },
          {
            key: 'merchantId',
            label: 'Merchant owner',
            type: 'select',
            options: [{ value: '', label: 'Unassigned' }, ...merchantOpts],
          },
          { key: 'salonCategory', label: 'Category', type: 'text', defaultValue: 'Unisex Studio' },
          { key: 'openingDate', label: 'Opening date (YYYY-MM-DD)', type: 'text' },
          { key: 'studioPhone', label: 'Studio phone', type: 'text' },
          { key: 'addressLine1', label: 'Address line 1', type: 'text' },
          { key: 'locality', label: 'Locality', type: 'text' },
          { key: 'city', label: 'City', type: 'text' },
          { key: 'state', label: 'State', type: 'text' },
          { key: 'pincode', label: '6-digit PIN code', type: 'text' },
          { key: 'totalChairs', label: 'Total chairs', type: 'number', defaultValue: 4 },
          { key: 'openingTime', label: 'Opening time', type: 'text', defaultValue: '09:00 AM' },
          { key: 'closingTime', label: 'Closing time', type: 'text', defaultValue: '09:00 PM' },
          { key: 'amenitiesText', label: 'Amenities (comma-separated)', type: 'text' },
          { key: 'about', label: 'About studio', type: 'textarea' },
          { key: 'isVerified', label: 'Studio verified', type: 'checkbox', defaultValue: false },
          { key: 'isAcceptingBookings', label: 'Accepting bookings', type: 'checkbox', defaultValue: true },
        ],
      };

    case 'Bookings':
      return {
        title: 'Edit booking',
        fields: [
          { key: 'serviceName', label: 'Service name', type: 'text', required: true },
          { key: 'barberName', label: 'Barber / staff', type: 'text', required: true },
          { key: 'price', label: 'Price (INR)', type: 'number', required: true },
          {
            key: 'status',
            label: 'Status',
            type: 'select',
            options: [
              { value: 'upcoming', label: 'Upcoming' },
              { value: 'live', label: 'Live' },
              { value: 'completed', label: 'Completed' },
              { value: 'cancelled', label: 'Cancelled' },
            ],
          },
          { key: 'dateLabel', label: 'Date label', type: 'text' },
          { key: 'timeSlot', label: 'Time slot', type: 'text' },
          { key: 'chairLabel', label: 'Chair label', type: 'text' },
          { key: 'cancelReason', label: 'Cancel reason (if cancelled)', type: 'text' },
          { key: 'isPrepaid', label: 'Prepaid', type: 'checkbox' },
        ],
      };

    case 'Services':
      return {
        title: isEdit ? 'Edit service' : 'New service',
        fields: [
          { key: 'studioId', label: 'Studio', type: 'select', required: true, options: studiosOpts },
          { key: 'name', label: 'Service name', type: 'text', required: true },
          { key: 'category', label: 'Category', type: 'text' },
          {
            key: 'targetGender',
            label: 'Target audience',
            type: 'select',
            defaultValue: 'unisex',
            options: [
              { value: 'unisex', label: 'Unisex' },
              { value: 'men', label: 'Men' },
              { value: 'women', label: 'Women' },
            ],
          },
          { key: 'durationMinutes', label: 'Duration (minutes)', type: 'number', required: true, defaultValue: 30 },
          { key: 'price', label: 'Price (INR)', type: 'number', required: true },
          { key: 'description', label: 'Description', type: 'textarea' },
          { key: 'isActive', label: 'Active in catalog', type: 'checkbox', defaultValue: true },
        ],
      };

    case 'Staff':
      return {
        title: isEdit ? 'Edit staff member' : 'New staff member',
        fields: [
          { key: 'studioId', label: 'Studio', type: 'select', required: true, options: studiosOpts },
          { key: 'name', label: 'Name', type: 'text', required: true },
          {
            key: 'roleDesignation',
            label: 'Role / Designation',
            type: 'text',
            placeholder: 'e.g. Senior Stylist, Master Barber, Manager',
          },
          { key: 'specialty', label: 'Specialty', type: 'text' },
          { key: 'experienceYears', label: 'Experience (years)', type: 'number', defaultValue: 2 },
          { key: 'rating', label: 'Rating (0-5)', type: 'number', defaultValue: 4.8 },
          { key: 'shiftLabel', label: 'Shift label', type: 'text', defaultValue: '10:00 AM - 7:00 PM' },
          { key: 'isOnFloor', label: 'On floor now', type: 'checkbox', defaultValue: true },
          { key: 'isIdVerified', label: 'ID verified', type: 'checkbox', defaultValue: false },
          { key: 'isSelfieVerified', label: 'Selfie verified', type: 'checkbox', defaultValue: false },
        ],
      };

    case 'Payouts':
      return {
        title: 'Record merchant payout',
        fields: [
          { key: 'merchantId', label: 'Merchant', type: 'select', required: true, options: merchantOpts },
          { key: 'amount', label: 'Amount (INR)', type: 'number', required: true },
          {
            key: 'status',
            label: 'Initial status',
            type: 'select',
            defaultValue: 'pending',
            options: [
              { value: 'pending', label: 'Pending' },
              { value: 'processing', label: 'Processing' },
              { value: 'paid', label: 'Paid' },
              { value: 'failed', label: 'Failed' },
              { value: 'rejected', label: 'Rejected' },
            ],
          },
          { key: 'dateLabel', label: 'Date label', type: 'text' },
        ],
      };

    case 'Memberships':
      return {
        title: isEdit ? 'Edit membership' : 'Assign membership',
        fields: [
          { key: 'consumerId', label: 'Consumer', type: 'select', required: true, options: consumerOpts },
          { key: 'planId', label: 'Plan', type: 'select', required: true, options: planOpts },
          {
            key: 'status',
            label: 'Status',
            type: 'select',
            defaultValue: 'active',
            options: [
              { value: 'active', label: 'Active' },
              { value: 'cancelled', label: 'Cancelled' },
              { value: 'expired', label: 'Expired' },
            ],
          },
          { key: 'renewalDate', label: 'Renewal date label', type: 'text' },
          { key: 'savedThisMonth', label: 'Saved this month (INR)', type: 'number', defaultValue: 0 },
        ],
      };

    case 'Plans':
      return {
        title: isEdit ? 'Edit membership plan' : 'New membership plan',
        fields: [
          { key: 'name', label: 'Plan name', type: 'text', required: true },
          { key: 'tagline', label: 'Tagline', type: 'text' },
          { key: 'monthlyPrice', label: 'Monthly price (INR)', type: 'number', required: true },
          { key: 'annualPrice', label: 'Annual price (INR)', type: 'number' },
          { key: 'badge', label: 'Badge (e.g. Recommended)', type: 'text' },
          { key: 'perksText', label: 'Perks (one per line or comma-separated)', type: 'textarea', required: true },
          { key: 'isPopular', label: 'Mark as popular', type: 'checkbox', defaultValue: false },
        ],
      };

    case 'Studio media':
      return {
        title: isEdit ? 'Edit studio media' : 'Add studio media',
        fields: [
          { key: 'studioId', label: 'Studio', type: 'select', required: true, options: studiosOpts },
          {
            key: 'mediaRole',
            label: 'Media role',
            type: 'select',
            defaultValue: 'slider',
            options: [
              { value: 'cover', label: 'Cover' },
              { value: 'slider', label: 'Slider' },
              { value: 'storefront', label: 'Storefront' },
            ],
          },
          { key: 'categoryTag', label: 'Category tag', type: 'text' },
          { key: 'imageUrl', label: 'Image URL or asset path', type: 'text', required: true },
          { key: 'sortOrder', label: 'Sort order', type: 'number', defaultValue: 0 },
        ],
      };

    case 'Notifications':
      return {
        title: 'Send notification',
        fields: [
          {
            key: 'role',
            label: 'Target audience role',
            type: 'select',
            defaultValue: 'consumer',
            options: [
              { value: 'consumer', label: 'Consumer' },
              { value: 'merchant', label: 'Merchant' },
              { value: 'admin', label: 'Admin' },
            ],
          },
          { key: 'userId', label: 'Specific user ID (blank = broadcast)', type: 'text' },
          { key: 'title', label: 'Title', type: 'text', required: true },
          { key: 'message', label: 'Message', type: 'textarea' },
          { key: 'type', label: 'Type', type: 'text', defaultValue: 'system' },
          { key: 'targetRoute', label: 'Target app route', type: 'text' },
        ],
      };

    default:
      return null;
  }
}

function buildInitialValues(spec, record) {
  const initial = {};
  if (!spec) return initial;
  spec.fields.forEach((field) => {
    let val = record ? record[field.key] : undefined;
    if (field.key === 'amenitiesText') {
      val = Array.isArray(record?.amenities) ? record.amenities.join(', ') : '';
    } else if (field.key === 'perksText') {
      val = Array.isArray(record?.perks) ? record.perks.join('\n') : '';
    } else if (field.key === 'status' && record?.rawStatus) {
      val = record.rawStatus;
    } else if (field.key === 'mediaRole' && record?.rawMediaRole) {
      val = record.rawMediaRole;
    } else if (field.key === 'role' && record?.rawRole) {
      val = record.rawRole;
    } else if (field.key === 'roleDesignation' && record?.rawRoleDesignation !== undefined) {
      val = record.rawRoleDesignation;
    } else if (field.key === 'specialty' && record?.rawSpecialty !== undefined) {
      val = record.rawSpecialty;
    } else if (field.key === 'password') {
      val = '';
    }
    if (val === undefined || val === null) {
      if (field.type === 'checkbox') {
        val = Boolean(field.defaultValue);
      } else if (field.type === 'select' && field.defaultValue === undefined && field.options?.length) {
        val = field.options[0].value;
      } else {
        val = field.defaultValue ?? '';
      }
    }
    initial[field.key] = val;
  });
  return initial;
}

export function RecordFormDrawer({ active, editingRecord, lookups, busy, error, onClose, onSubmit }) {
  const spec = getFormSpec(active, editingRecord, lookups);
  const [values, setValues] = useState(() => buildInitialValues(spec, editingRecord));

  useEffect(() => {
    setValues(buildInitialValues(getFormSpec(active, editingRecord, lookups), editingRecord));
  }, [active, editingRecord]);

  if (!spec) return null;

  const setField = (key, val) => {
    setValues((prev) => ({ ...prev, [key]: val }));
  };

  const handleSubmit = (event) => {
    event.preventDefault();
    const payload = { ...values };
    if (editingRecord?.id) {
      payload.id = editingRecord.id;
    }
    if (active === 'Studios' && typeof payload.amenitiesText === 'string') {
      payload.amenities = payload.amenitiesText
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
      delete payload.amenitiesText;
    }
    if (active === 'Plans' && typeof payload.perksText === 'string') {
      payload.perks = payload.perksText
        .split(/\r?\n|,/)
        .map((s) => s.trim())
        .filter(Boolean);
      delete payload.perksText;
    }
    if (active === 'Bookings' && editingRecord?.id) {
      payload.bookingId = editingRecord.id;
      payload.action = 'update';
    }
    onSubmit(payload);
  };

  return (
    <div
      className="drawer-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <aside className="detail-drawer">
        <div className="drawer-top">
          <span>{spec.title.toUpperCase()}</span>
          <button className="icon-button" onClick={onClose} aria-label="Close form">
            ×
          </button>
        </div>

        <form className="drawer-form" onSubmit={handleSubmit}>
          <div className="drawer-form-fields">
            {error && (
              <div className="auth-error" role="alert">
                {error}
              </div>
            )}

            {spec.fields.map((field) => (
              <label
                key={field.key}
                className={field.type === 'checkbox' ? 'form-checkbox-row' : 'form-field-group'}
              >
                <span>{field.label}</span>
                {field.type === 'select' ? (
                  <select
                    value={values[field.key] ?? ''}
                    required={field.required}
                    onChange={(e) => setField(field.key, e.target.value)}
                  >
                    {(field.options || []).map((opt) => (
                      <option key={opt.value} value={opt.value}>
                        {opt.label}
                      </option>
                    ))}
                  </select>
                ) : field.type === 'textarea' ? (
                  <textarea
                    rows={3}
                    value={values[field.key] ?? ''}
                    required={field.required}
                    placeholder={field.placeholder || ''}
                    onChange={(e) => setField(field.key, e.target.value)}
                  />
                ) : field.type === 'checkbox' ? (
                  <input
                    type="checkbox"
                    checked={Boolean(values[field.key])}
                    onChange={(e) => setField(field.key, e.target.checked)}
                  />
                ) : (
                  <input
                    type={field.type}
                    step={field.type === 'number' ? 'any' : undefined}
                    value={values[field.key] ?? ''}
                    required={field.required}
                    placeholder={field.placeholder || ''}
                    onChange={(e) => setField(field.key, e.target.value)}
                  />
                )}
              </label>
            ))}
          </div>

          <div className="drawer-footer">
            <div className="action-row">
              <button type="submit" className="button button-dark drawer-action" disabled={busy}>
                {busy ? 'Saving…' : 'Save changes'}
              </button>
              <button type="button" className="button button-light" onClick={onClose} disabled={busy}>
                Cancel
              </button>
            </div>
          </div>
        </form>
      </aside>
    </div>
  );
}
