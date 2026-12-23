import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  API_BASE_URL,
  deleteAdminBooking,
  deleteAdminConsumer,
  deleteAdminMedia,
  deleteAdminMembership,
  deleteAdminMerchant,
  deleteAdminNotification,
  deleteAdminPlan,
  deleteAdminService,
  deleteAdminStaff,
  deleteAdminStudio,
  getAdminOverview,
  getHealth,
  loginAdmin,
  logoutAdmin,
  markAllAdminNotificationsRead,
  markAdminNotificationRead,
  performAdminBookingAction,
  saveAdminConsumer,
  saveAdminMedia,
  saveAdminMembership,
  saveAdminMerchant,
  saveAdminPlan,
  saveAdminService,
  saveAdminStaff,
  saveAdminStudio,
  sendAdminNotification,
  toggleAdminService,
  toggleAdminStaff,
  toggleAdminStudioBookings,
  toggleAdminStudioVerify,
  updateAdminPayoutStatus,
  updateAdminVerification,
  verifyAdminStaff,
} from './api.js';
import {
  navSections,
  normalizeRecords,
  pageData,
  resourceLoaders,
  initials,
} from './adminConfig.js';
import { DetailDrawer, RecordFormDrawer } from './components/AdminDrawers.jsx';
import { OverviewDashboard } from './components/OverviewDashboard.jsx';
import { RegistrationOtpsPage } from './components/RegistrationOtpsPage.jsx';
import { Cell, Icon } from './components/UiParts.jsx';

const SESSION_KEY = 'naiyo-admin-session';
const LEGACY_MERCHANT_SESSION_KEY = 'naiyo-merchant-session';

const emptyData = {
  overview: null,
  bookings: [],
  studios: [],
  verification: [],
  consumers: [],
  merchants: [],
  services: [],
  masterCatalog: [],
  staff: [],
  payouts: [],
  memberships: [],
  plans: [],
  media: [],
  notifications: [],
  otpActivity: [],
  registrationOtps: { temporary: true, smtpConfigured: false, mailDriver: 'auto', items: [] },
};

function readSession() {
  try {
    sessionStorage.removeItem(LEGACY_MERCHANT_SESSION_KEY);
    const value = sessionStorage.getItem(SESSION_KEY);
    const parsed = value ? JSON.parse(value) : null;
    if (parsed?.token && parsed?.user?.role === 'admin') {
      return parsed;
    }
    if (value) {
      sessionStorage.removeItem(SESSION_KEY);
    }
    return null;
  } catch {
    return null;
  }
}

async function fetchWorkspace(token, period = 'weekly') {
  const settled = await Promise.allSettled(
    resourceLoaders.map(([, loader]) => loader(token, period)),
  );

  const data = { ...emptyData };
  const errors = {};
  let unauthorized = false;
  let forbidden = false;

  settled.forEach((result, index) => {
    const [key] = resourceLoaders[index];
    if (result.status === 'fulfilled') {
      const value = result.value;
      data[key] = ['overview', 'registrationOtps'].includes(key)
        ? value
        : Array.isArray(value)
          ? value
          : [];
    } else {
      errors[key] = result.reason?.message || 'Could not load this resource.';
      if (result.reason?.status === 401) unauthorized = true;
      if (result.reason?.status === 403) forbidden = true;
    }
  });

  return { data, errors, unauthorized, forbidden };
}

function matchesPageFilter(active, row, filter) {
  if (filter === 'All') return true;
  const target = filter.toLowerCase();
  if (active === 'Studios') {
    if (target === 'verified') return Boolean(row.isVerified);
    if (target === 'unverified') return !row.isVerified;
    if (target === 'accepting') return Boolean(row.isAcceptingBookings);
    if (target === 'paused') return !row.isAcceptingBookings;
  }
  if (active === 'Staff') {
    const floor = String(row.floor || '').toLowerCase();
    const verified = String(row.verified || '').toLowerCase();
    if (target === 'on floor' || target === 'off floor') return floor === target;
    if (target === 'verified') return verified.includes('id + selfie verified');
    if (target === 'incomplete') return verified.includes('incomplete');
  }
  if (active === 'Notifications') {
    const status = String(row.status || '').toLowerCase();
    const role = String(row.rawRole || row.role || '').toLowerCase();
    if (['read', 'unread'].includes(target)) return status === target;
    return role === target;
  }
  if (active === 'Master catalog') {
    return String(row.rawGenderTarget || row.genderTarget || '').toLowerCase() === target;
  }
  if (active === 'Plans') {
    return String(row.popularLabel || '').toLowerCase() === target;
  }
  if (active === 'Studio media') {
    return String(row.rawMediaRole || row.mediaRole || '').toLowerCase() === target;
  }
  return String(row.status || row.floor || '').toLowerCase() === target;
}

function App() {
  const [session, setSession] = useState(readSession);
  const [health, setHealth] = useState({ status: 'checking', message: 'Checking API…' });
  const [apiData, setApiData] = useState(emptyData);
  const [loadErrors, setLoadErrors] = useState({});
  const [loading, setLoading] = useState(false);
  const [actionBusy, setActionBusy] = useState(false);
  const [period, setPeriod] = useState('weekly');
  const [active, setActive] = useState('Overview');
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState('All');
  const [selected, setSelected] = useState(null);
  const verificationListRef = useRef(null);
  const verificationDetailRef = useRef(null);
  const [formState, setFormState] = useState(null);
  const [formError, setFormError] = useState('');
  const [toast, setToast] = useState('');
  const [authError, setAuthError] = useState('');
  const [loginBusy, setLoginBusy] = useState(false);
  const [mobileNav, setMobileNav] = useState(false);

  const notify = useCallback((message) => {
    setToast(message);
    window.setTimeout(() => setToast(''), 3200);
  }, []);

  const checkHealth = useCallback((signal) => {
    setHealth({ status: 'checking', message: 'Checking API…' });
    return getHealth(signal)
      .then((result) => {
        setHealth({
          status: 'healthy',
          message: result?.database === 'connected' ? 'API and database are healthy' : 'API is reachable',
        });
      })
      .catch((error) => {
        if (error && error.name === 'AbortError') return;
        setHealth({ status: 'offline', message: error.message });
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    checkHealth(controller.signal);
    return () => controller.abort();
  }, [checkHealth]);

  useEffect(() => {
    if (!session?.token || session?.user?.role !== 'admin') {
      if (session) {
        sessionStorage.removeItem(SESSION_KEY);
        setSession(null);
        setAuthError('Access restricted to admin accounts.');
      }
      setApiData(emptyData);
      setLoadErrors({});
      setLoading(false);
      return undefined;
    }

    let cancelled = false;
    setLoading(true);
    fetchWorkspace(session.token, period).then((result) => {
      if (cancelled) return;
      if (result.unauthorized) {
        sessionStorage.removeItem(SESSION_KEY);
        setSession(null);
        setAuthError('Your admin session expired. Sign in again to continue.');
        setApiData(emptyData);
      } else if (result.forbidden && Object.keys(result.errors).length === resourceLoaders.length) {
        sessionStorage.removeItem(SESSION_KEY);
        setSession(null);
        setAuthError('Access denied. Only admin accounts are permitted in this portal.');
        setApiData(emptyData);
      } else {
        setApiData(result.data);
        setLoadErrors(result.errors);
      }
      setLoading(false);
    });
    return () => {
      cancelled = true;
    };
  }, [session]);

  const records = useMemo(() => normalizeRecords(apiData), [apiData]);
  const pageConfig = pageData[active];
  const rows = useMemo(() => {
    if (!pageConfig) return [];
    const source = records[active] || [];
    const needle = query.trim().toLowerCase();
    return source.filter((row) => {
      const matchesQuery = !needle || JSON.stringify(row).toLowerCase().includes(needle);
      return matchesQuery && matchesPageFilter(active, row, filter);
    });
  }, [active, filter, pageConfig, query, records]);

  const signIn = async (email, password) => {
    setLoginBusy(true);
    setAuthError('');
    try {
      const nextSession = await loginAdmin(email, password);
      sessionStorage.setItem(SESSION_KEY, JSON.stringify(nextSession));
      setSession(nextSession);
      setActive('Overview');
      setQuery('');
      setFilter('All');
    } catch (error) {
      setAuthError(error.message || 'Admin sign in failed.');
    } finally {
      setLoginBusy(false);
    }
  };

  const signOut = () => {
    const token = session?.token;
    logoutAdmin(token).catch(() => {});
    sessionStorage.removeItem(SESSION_KEY);
    setSession(null);
    setApiData(emptyData);
    setLoadErrors({});
    setSelected(null);
    setFormState(null);
    setActive('Overview');
    setAuthError('');
  };

  const refresh = useCallback(
    async (silent = false, nextPeriod = period) => {
      if (!session?.token) return null;
      setLoading(true);
      const result = await fetchWorkspace(session.token, nextPeriod);
      if (result.unauthorized) {
        signOut();
        setAuthError('Your admin session expired. Sign in again to continue.');
        return null;
      }
      setApiData(result.data);
      setLoadErrors(result.errors);
      setLoading(false);
      if (!silent) {
        notify(Object.keys(result.errors).length ? 'Some API resources could not be refreshed.' : 'Live data refreshed.');
      }
      return result.data;
    },
    [notify, period, session?.token],
  );

  const changePeriod = async (nextPeriod) => {
    setPeriod(nextPeriod);
    if (!session?.token) return;
    try {
      const overview = await getAdminOverview(session.token, nextPeriod);
      setApiData((prev) => ({ ...prev, overview }));
    } catch (error) {
      notify(error.message || 'Could not update period summary.');
    }
  };

  const openPage = (page) => {
    setActive(page);
    setFilter('All');
    setQuery('');
    setSelected(null);
    setFormState(null);
    setFormError('');
    setMobileNav(false);
  };

  const exportCsv = () => {
    const data = active === 'Overview' ? records.Bookings : rows;
    if (!data.length) return notify('There are no live records to export.');
    const keys = Object.keys(data[0]).filter(
      (k) => !['rawStatus', 'rawMediaRole', 'rawRole', 'rawRoleDesignation', 'rawSpecialty'].includes(k),
    );
    const csv = [
      keys.join(','),
      ...data.map((row) =>
        keys
          .map((key) => '"' + String(row[key] ?? '').replaceAll('"', '""') + '"')
          .join(','),
      ),
    ].join('\n');
    const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8;' }));
    const link = document.createElement('a');
    link.href = url;
    link.download = 'naiyo-' + active.toLowerCase().replaceAll(' ', '-') + '.csv';
    link.click();
    URL.revokeObjectURL(url);
    notify('Live records exported.');
  };

  const syncSelectedAfterRefresh = (nextData, targetPage, targetId) => {
    if (!nextData || !targetId) {
      setSelected(null);
      return;
    }
    const normalized = normalizeRecords(nextData);
    const hit = (normalized[targetPage] || []).find((r) => r.id === targetId) || null;
    setSelected(hit);
  };

  const handleDrawerAction = async (actionType, record, extra = {}) => {
    if (!session?.token || !record) return;
    setActionBusy(true);
    try {
      const targetPage = active === 'Overview' ? 'Bookings' : active;
      let keepSelected = true;

      if (actionType === 'booking-start') {
        await performAdminBookingAction(session.token, { bookingId: record.id, action: 'start' });
        notify('Booking session started.');
      } else if (actionType === 'booking-end') {
        await performAdminBookingAction(session.token, { bookingId: record.id, action: 'end' });
        notify('Booking marked completed.');
      } else if (actionType === 'booking-reschedule') {
        await performAdminBookingAction(session.token, {
          bookingId: record.id,
          action: 'reschedule',
          dateLabel: extra.dateLabel,
          timeSlot: extra.timeSlot,
        });
        notify('Booking rescheduled.');
      } else if (actionType === 'booking-cancel') {
        await performAdminBookingAction(session.token, {
          bookingId: record.id,
          action: 'cancel',
          reason: extra.reason || '',
        });
        notify('Booking cancelled.');
      } else if (actionType === 'studio-toggle-bookings') {
        await toggleAdminStudioBookings(session.token, record.id, !record.isAcceptingBookings);
        notify('Studio booking availability updated.');
      } else if (actionType === 'studio-toggle-verify') {
        await toggleAdminStudioVerify(session.token, record.id, !record.isVerified);
        notify('Studio verification status updated.');
      } else if (actionType === 'document-review-finalize') {
        const result = await updateAdminVerification(session.token, {
          studioId: record.studioId || record.id,
          status: extra.status,
          reason: extra.reason || '',
          documentDecisions: extra.documentDecisions || [],
          notification: extra.notification || null,
        });
        const emailStatus = result?.emailDelivery?.status;
        if (result?.emailDelivery?.sent) {
          notify('Review finalized. Consolidated email & in-app notification sent.');
        } else if (emailStatus === 'smtp_not_configured') {
          notify('Review finalized & in-app notification sent (SMTP not configured for email).');
        } else if (emailStatus === 'failed') {
          notify('Review finalized & in-app notification sent, but email delivery failed.');
        } else {
          notify('Document review finalized with one consolidated decision.');
        }
      } else if (actionType === 'verify-status') {
        await updateAdminVerification(session.token, {
          studioId: record.studioId || record.id,
          status: extra.status,
          reason: extra.reason || '',
        });
        notify('Verification status updated to ' + extra.status.replaceAll('_', ' ') + '.');
      } else if (actionType === 'payout-status') {
        await updateAdminPayoutStatus(session.token, { payoutId: record.id, status: extra.status });
        notify('Payout status updated to ' + extra.status + '.');
      } else if (actionType === 'service-toggle') {
        await toggleAdminService(session.token, record.id, !record.isActive);
        notify('Service availability updated.');
      } else if (actionType === 'staff-toggle') {
        await toggleAdminStaff(session.token, record.id, !record.isOnFloor);
        notify('Staff floor status updated.');
      } else if (actionType === 'staff-verify') {
        const nextVerify = !(record.isIdVerified && record.isSelfieVerified);
        await verifyAdminStaff(session.token, {
          staffId: record.id,
          isIdVerified: nextVerify,
          isSelfieVerified: nextVerify,
        });
        notify('Staff identity verification updated.');
      } else if (actionType === 'notification-read') {
        await markAdminNotificationRead(session.token, record.id);
        notify('Notification marked read.');
      } else if (actionType === 'delete') {
        keepSelected = false;
        if (targetPage === 'Bookings') await deleteAdminBooking(session.token, record.id);
        else if (targetPage === 'Studios') await deleteAdminStudio(session.token, record.id);
        else if (targetPage === 'Consumers') await deleteAdminConsumer(session.token, record.id);
        else if (targetPage === 'Merchants') await deleteAdminMerchant(session.token, record.id);
        else if (targetPage === 'Services') await deleteAdminService(session.token, record.id);
        else if (targetPage === 'Staff') await deleteAdminStaff(session.token, record.id);
        else if (targetPage === 'Memberships') await deleteAdminMembership(session.token, record.id);
        else if (targetPage === 'Plans') await deleteAdminPlan(session.token, record.id);
        else if (targetPage === 'Studio media') await deleteAdminMedia(session.token, record.id);
        else if (targetPage === 'Notifications') await deleteAdminNotification(session.token, record.id);
        notify('Record deleted.');
      }

      const nextData = await refresh(true);
      syncSelectedAfterRefresh(nextData, targetPage, keepSelected ? record.id : null);
      return true;
    } catch (error) {
      notify(error.message || 'Action failed.');
      return false;
    } finally {
      setActionBusy(false);
    }
  };

  const handleFormSubmit = async (payload) => {
    if (!session?.token || !formState) return;
    setActionBusy(true);
    setFormError('');
    try {
      const targetPage = formState.page;
      if (targetPage === 'Consumers') await saveAdminConsumer(session.token, payload);
      else if (targetPage === 'Merchants') await saveAdminMerchant(session.token, payload);
      else if (targetPage === 'Studios') await saveAdminStudio(session.token, payload);
      else if (targetPage === 'Bookings') await performAdminBookingAction(session.token, payload);
      else if (targetPage === 'Services') await saveAdminService(session.token, payload);
      else if (targetPage === 'Staff') await saveAdminStaff(session.token, payload);
      else if (targetPage === 'Payouts') await updateAdminPayoutStatus(session.token, payload);
      else if (targetPage === 'Memberships') await saveAdminMembership(session.token, payload);
      else if (targetPage === 'Plans') await saveAdminPlan(session.token, payload);
      else if (targetPage === 'Studio media') await saveAdminMedia(session.token, payload);
      else if (targetPage === 'Notifications') await sendAdminNotification(session.token, payload);

      const nextData = await refresh(true);
      if (formState.record?.id) {
        syncSelectedAfterRefresh(nextData, targetPage, formState.record.id);
      }
      setFormState(null);
      notify(targetPage === 'Notifications' ? 'Notification sent.' : 'Changes saved.');
    } catch (error) {
      setFormError(error.message || 'Could not save changes.');
    } finally {
      setActionBusy(false);
    }
  };

  const handleMarkAllRead = async () => {
    if (!session?.token) return;
    setActionBusy(true);
    try {
      await markAllAdminNotificationsRead(session.token, 'all');
      await refresh(true);
      notify('All notifications marked read.');
    } catch (error) {
      notify(error.message || 'Unable to mark notifications read.');
    } finally {
      setActionBusy(false);
    }
  };

  const handleVerificationSelect = (record) => {
    setSelected(record);
    window.requestAnimationFrame(() =>
      verificationDetailRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }),
    );
  };

  const returnToVerificationList = () => {
    setSelected(null);
    window.requestAnimationFrame(() =>
      verificationListRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }),
    );
  };

  if (!session || session?.user?.role !== 'admin') {
    return (
      <LoginScreen
        health={health}
        error={authError}
        busy={loginBusy}
        onRetryHealth={() => checkHealth()}
        onSubmit={signIn}
      />
    );
  }

  const currentErrorKey = pageConfig?.source;
  const currentError = currentErrorKey ? loadErrors[currentErrorKey] : '';
  const unreadNotifCount = (apiData.notifications || []).filter((n) => !n.isRead).length;
  const isVerificationDetail = active === 'Verification' && Boolean(selected);
  const pendingVerifyCount = (apiData.verification || []).filter((v) =>
    ['submitted', 'under_review'].includes(String(v.verificationStatus || '').toLowerCase()),
  ).length;
  const activeOtpCount = (apiData.registrationOtps?.items || []).filter((item) => item.status === 'active').length;

  return (
    <div className="app-shell">
      <aside className={'sidebar ' + (mobileNav ? 'sidebar-open' : '')}>
        <div className="brand-row">
          <div className="brand-mark">
            n<span>.</span>
          </div>
          <div>
            <div className="brand-name">naiyo</div>
            <div className="brand-caption">ADMIN PORTAL</div>
          </div>
          <button
            className="icon-button sidebar-close"
            onClick={() => setMobileNav(false)}
            aria-label="Close navigation"
          >
            ×
          </button>
        </div>

        <div className="workspace-switcher">
          <div className="workspace-symbol">A</div>
          <div className="workspace-copy">
            <strong>Naiyo Control</strong>
            <span>{(apiData.studios || []).length} studios · Admin API</span>
          </div>
          <span className="switch-caret">⌄</span>
        </div>

        <nav className="main-nav" aria-label="Main navigation">
          {navSections.map((group) => (
            <div className="nav-group" key={group.label}>
              <div className="nav-label">{group.label}</div>
              {group.items.map(([label, icon]) => {
                const badgeCount =
                  label === 'Notifications'
                    ? unreadNotifCount
                    : label === 'Verification'
                      ? pendingVerifyCount
                      : label === 'Registration OTPs'
                        ? activeOtpCount
                        : 0;
                return (
                  <button
                    key={label}
                    className={'nav-item ' + (active === label ? 'active' : '')}
                    onClick={() => openPage(label)}
                  >
                    <Icon name={icon} />
                    <span>{label}</span>
                    {label === 'Registration OTPs' && badgeCount === 0 && (
                      <span className="nav-temp-tag">TEMP</span>
                    )}
                    {badgeCount > 0 && <span className="nav-count">{badgeCount}</span>}
                  </button>
                );
              })}
            </div>
          ))}
        </nav>

        <div className="sidebar-bottom">
          <div className="help-card">
            <div className="help-orb">i</div>
            <strong>Full Admin API Active</strong>
            <p>
              Connected to <code>/admin/*</code> endpoints with full CRUD, KYC review, payouts, and notifications.
            </p>
            <button onClick={() => openPage('Verification')}>
              Open KYC queue <Icon name="arrow" />
            </button>
          </div>
          <div className="admin-profile">
            <div className="avatar avatar-lime">
              {initials(session.user?.name || session.user?.email)}
            </div>
            <div className="admin-copy">
              <strong>{session.user?.name || 'Admin account'}</strong>
              <span>{session.user?.email || 'Signed in'}</span>
            </div>
            <button className="signout-link" onClick={signOut} title="Sign out">
              ↗
            </button>
          </div>
        </div>
      </aside>

      <main className="main-area">
        <header className="topbar">
          <div className="breadcrumbs">
            <button
              className="mobile-menu icon-button"
              onClick={() => setMobileNav(true)}
              aria-label="Open navigation"
            >
              ☰
            </button>
            <span>Admin</span>
            <Icon name="chevron" />
            <strong>{active}</strong>
            {isVerificationDetail && (
              <>
                <Icon name="chevron" />
                <strong className="breadcrumb-studio" aria-current="page">
                  {selected.name || selected.studioName || 'Studio details'}
                </strong>
              </>
            )}
          </div>
          <div className="topbar-actions">
            <label className="global-search">
              <Icon name="search" />
              <input
                aria-label="Search live records"
                placeholder="Search live records..."
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
              <kbd>/</kbd>
            </label>
            <button
              className="button button-light refresh-button"
              onClick={() => refresh(false)}
              disabled={loading}
            >
              {loading ? 'Loading…' : 'Refresh'}
            </button>
            <div className="top-avatar">
              {initials(session.user?.name || session.user?.email)}
            </div>
          </div>
        </header>

        <div className="content-wrap">
          <div className="records-view-shell" ref={verificationListRef}>
            {active === 'Overview' ? (
              <OverviewDashboard
                overview={apiData.overview}
                records={records}
                errors={loadErrors}
                loading={loading}
                period={period}
                onChangePeriod={changePeriod}
                onNavigate={openPage}
                onSelectBooking={setSelected}
                onExport={exportCsv}
                query={query}
              />
            ) : active === 'Registration OTPs' ? (
              <RegistrationOtpsPage
                token={session.token}
                data={apiData.registrationOtps}
                error={loadErrors.registrationOtps}
                loading={loading}
                query={query}
                setQuery={setQuery}
                onUpdateData={(next) =>
                  setApiData((prev) => ({ ...prev, registrationOtps: next }))
                }
                onSelect={setSelected}
                onNotify={notify}
              />
            ) : (
              <RecordsPage
                active={active}
                rows={rows}
                sourceRows={records[active] || []}
                config={pageConfig}
                query={query}
                setQuery={setQuery}
                filter={filter}
                setFilter={setFilter}
                onSelect={active === 'Verification' ? handleVerificationSelect : setSelected}
                selectedId={active === 'Verification' ? selected?.id : undefined}
                onCreate={
                  pageConfig.createLabel
                    ? () => {
                        setFormError('');
                        setFormState({ page: active, record: null });
                      }
                    : null
                }
                onMarkAllRead={active === 'Notifications' ? handleMarkAllRead : null}
                onExport={exportCsv}
                error={currentError}
                loading={loading}
                busy={actionBusy}
              />
            )}
          </div>
          {isVerificationDetail && (
            <div className="verification-detail-view" ref={verificationDetailRef}>
              <DetailDrawer
                active="Verification"
                record={selected}
                token={session.token}
                onClose={returnToVerificationList}
                onEdit={(record) => {
                  setFormError('');
                  setFormState({ page: 'Verification', record });
                }}
                onAction={handleDrawerAction}
                busy={actionBusy}
                embedded
              />
            </div>
          )}
        </div>
      </main>

      {selected && !isVerificationDetail && (
        <DetailDrawer
          active={active === 'Overview' ? 'Bookings' : active}
          record={selected}
          token={session.token}
          onClose={() => setSelected(null)}
          onEdit={(record) => {
            setFormError('');
            setFormState({ page: active === 'Overview' ? 'Bookings' : active, record });
          }}
          onAction={handleDrawerAction}
          busy={actionBusy}
        />
      )}

      {formState && (
        <RecordFormDrawer
          active={formState.page}
          editingRecord={formState.record}
          lookups={{
            studios: apiData.studios || [],
            merchants: apiData.merchants || [],
            consumers: apiData.consumers || [],
            plans: apiData.plans || [],
          }}
          busy={actionBusy}
          error={formError}
          onClose={() => setFormState(null)}
          onSubmit={handleFormSubmit}
        />
      )}

      {toast && (
        <div className="toast">
          <span className="toast-check">
            <Icon name="check" />
          </span>
          {toast}
        </div>
      )}
    </div>
  );
}

function LoginScreen({ health, error, busy, onRetryHealth, onSubmit }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [localError, setLocalError] = useState('');

  const submit = (event) => {
    event.preventDefault();
    const cleanEmail = email.trim();
    if (!cleanEmail || !password) {
      setLocalError('Enter both your admin email and password.');
      return;
    }
    setLocalError('');
    onSubmit(cleanEmail, password);
  };

  const displayError = localError || error;

  return (
    <main className="auth-shell">
      <div className="auth-brand">
        <div className="brand-mark">
          n<span>.</span>
        </div>
        <div>
          <div className="brand-name">naiyo</div>
          <div className="brand-caption">ADMIN PORTAL</div>
        </div>
      </div>
      <section className="auth-card">
        <div className="eyebrow">
          ADMIN ACCESS ONLY <span className="eyebrow-line" />
        </div>
        <h1>Sign in to Naiyo Admin</h1>
        <p className="auth-intro">
          Only accounts assigned the <strong>admin</strong> role can enter this portal. Consumer and merchant accounts are rejected.
        </p>
        <div className={'api-health api-health-' + health.status}>
          <span className="demo-dot" />
          <div>
            <strong>
              {health.status === 'checking'
                ? 'Checking API'
                : health.status === 'healthy'
                  ? 'API reachable'
                  : 'API unavailable'}
            </strong>
            <span>{health.message}</span>
          </div>
          {health.status === 'offline' && (
            <button type="button" className="health-retry-btn" onClick={onRetryHealth}>
              Retry
            </button>
          )}
        </div>
        <div className="auth-role-row">
          <div className="auth-endpoint">
            <span>API endpoint</span>
            <code>{API_BASE_URL}</code>
          </div>
          <span className="role-badge">Role: admin</span>
        </div>
        {displayError && (
          <div className="auth-error" role="alert">
            {displayError}
          </div>
        )}
        <form className="auth-form" onSubmit={submit}>
          <label>
            Admin email
            <input
              type="email"
              autoComplete="username"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              placeholder="admin@naiyo.app"
            />
          </label>
          <label>
            Password
            <div className="password-field">
              <input
                type={showPassword ? 'text' : 'password'}
                autoComplete="current-password"
                required
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                placeholder="Enter admin password"
              />
              <button
                type="button"
                className="password-toggle"
                onClick={() => setShowPassword((value) => !value)}
                aria-label={showPassword ? 'Hide password' : 'Show password'}
              >
                {showPassword ? 'Hide' : 'Show'}
              </button>
            </div>
          </label>
          <button className="button button-dark auth-submit" disabled={busy}>
            {busy ? 'Verifying admin access…' : 'Sign in as admin'} <Icon name="arrow" />
          </button>
        </form>
        <div className="auth-footnote">
          <Icon name="shield" /> Authenticated via <code>POST /auth/login</code> with <code>role: &quot;admin&quot;</code>. Session stays in this browser tab only and is revoked on sign out.
        </div>
      </section>
    </main>
  );
}

function RecordsPage({
  active,
  rows,
  sourceRows,
  config,
  query,
  setQuery,
  filter,
  setFilter,
  onSelect,
  selectedId,
  onCreate,
  onMarkAllRead,
  onExport,
  error,
  loading,
  busy,
}) {
  return (
    <>
      <div className="page-heading list-heading">
        <div>
          <div className="eyebrow">
            LIVE ADMIN API <span className="eyebrow-line" />
          </div>
          <h1>{active}</h1>
          <p>{config.description}</p>
        </div>
        <div className="heading-actions">
          {onMarkAllRead && (
            <button className="button button-light" onClick={onMarkAllRead} disabled={busy}>
              <Icon name="check" /> Mark all read
            </button>
          )}
          <button className="button button-light" onClick={onExport}>
            <Icon name="download" /> Export CSV
          </button>
          {onCreate && (
            <button className="button button-dark" onClick={onCreate} disabled={busy}>
              <Icon name="plus" /> {config.createLabel}
            </button>
          )}
        </div>
      </div>

      <div className="list-toolbar">
        <label className="table-search">
          <Icon name="search" />
          <input
            placeholder={'Search ' + active.toLowerCase() + '...'}
            value={query}
            onChange={(event) => setQuery(event.target.value)}
          />
          <kbd>/</kbd>
        </label>
        <div className="toolbar-right">
          <div className="filter-select-wrap">
            <Icon name="filter" />
            <select
              value={filter}
              onChange={(event) => setFilter(event.target.value)}
              aria-label="Filter records"
            >
              {config.filterOptions.map((option) => (
                <option key={option}>{option}</option>
              ))}
            </select>
          </div>
          <span className="result-count">
            {rows.length} record{rows.length === 1 ? '' : 's'}
          </span>
        </div>
      </div>

      <section className="panel records-panel">
        <div className="table-scroller">
          <table className="records-table">
            <thead>
              <tr>
                {config.columns.map(([, label]) => (
                  <th key={label}>{label}</th>
                ))}
                <th aria-label="Open details" />
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr
                  className={'clickable-row' + (row.id === selectedId ? ' selected-row' : '')}
                  key={row.id}
                  tabIndex={active === 'Verification' ? 0 : undefined}
                  aria-selected={active === 'Verification' ? row.id === selectedId : undefined}
                  aria-label={active === 'Verification' ? `Review ${row.name || row.studioName || 'salon'}` : undefined}
                  onClick={() => onSelect(row)}
                  onKeyDown={(event) => {
                    if (active === 'Verification' && (event.key === 'Enter' || event.key === ' ')) {
                      event.preventDefault();
                      onSelect(row);
                    }
                  }}
                >
                  {config.columns.map(([key]) => (
                    <td key={key}>
                      <Cell value={row[key]} field={key} row={row} />
                    </td>
                  ))}
                  <td className="row-chevron">
                    <Icon name="chevron" />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {!rows.length && (
            <div className="empty-state">
              <div className="empty-symbol">
                <Icon name={error ? 'shield' : 'search'} />
              </div>
              <h3>
                {error
                  ? 'Could not load ' + active.toLowerCase()
                  : loading
                    ? 'Loading live records'
                    : query
                      ? 'No matching records'
                      : 'No records returned'}
              </h3>
              <p>
                {error ||
                  (loading
                    ? 'Waiting for the authenticated API response.'
                    : query
                      ? 'Try another search or filter.'
                      : 'The endpoint returned no records.')}
              </p>
            </div>
          )}
        </div>
        <div className="table-footer">
          <span>
            Showing <strong>{rows.length}</strong> of <strong>{sourceRows.length}</strong> API records
          </span>
          <span className="footer-note">
            {config.endpoint} · {config.readOnly ? 'read only' : 'click row to manage'}
          </span>
        </div>
      </section>
    </>
  );
}

export default App;
