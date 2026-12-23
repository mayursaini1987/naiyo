<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers.php';

$method = requireMethod(['GET', 'POST']);
$publicDir = dirname(__DIR__, 2) . '/storage/studio_media';
$kycDir = dirname(__DIR__, 2) . '/storage/merchant_kyc';

if ($method === 'GET') {
    $file = basename(trim((string) ($_GET['file'] ?? '')));
    if (preg_match('/^[a-zA-Z0-9_-]+\.(?:jpg|jpeg|png|webp|pdf)$/i', $file) !== 1) {
        errorResponse('Invalid media file name', 400);
    }
    $scope = strtolower(trim((string) ($_GET['scope'] ?? 'public')));
    if ($scope === 'kyc') {
        $claims = requireRole(['merchant', 'admin']);
        $pdo = db();
        $likePattern = '%' . escapeLike($file) . '%';
        $docMatchClause = "(
                    sc.pan_doc_url LIKE ? ESCAPE '!'
                 OR sc.gst_doc_url LIKE ? ESCAPE '!'
                 OR sc.entity_deed_doc_url LIKE ? ESCAPE '!'
                 OR sc.shop_act_doc_url LIKE ? ESCAPE '!'
                 OR sc.trade_license_doc_url LIKE ? ESCAPE '!'
                 OR sc.bank_proof_doc_url LIKE ? ESCAPE '!'
                 OR sc.kyc_id_front_url LIKE ? ESCAPE '!'
                 OR sc.kyc_id_back_url LIKE ? ESCAPE '!'
                 OR sc.owner_selfie_url LIKE ? ESCAPE '!'
               )";
        $docParams = array_fill(0, 9, $likePattern);
        $reviewMatchClause = '(sdr.document_url LIKE ? ESCAPE \'!\')';
        $versionMatchClause = '(sdv.file_url LIKE ? ESCAPE \'!\')';

        if ($claims['role'] === 'admin') {
            $stmt = $pdo->prepare("SELECT sc.id FROM studio_compliance sc WHERE $docMatchClause LIMIT 1");
            $stmt->execute($docParams);
            $found = (bool) $stmt->fetch();
            if (!$found) {
                try {
                    $rStmt = $pdo->prepare("SELECT sdr.id FROM studio_document_reviews sdr WHERE $reviewMatchClause LIMIT 1");
                    $rStmt->execute([$likePattern]);
                    $found = (bool) $rStmt->fetch();
                } catch (PDOException) {
                }
            }
            if (!$found) {
                try {
                    $vStmt = $pdo->prepare("SELECT sdv.id FROM studio_document_versions sdv WHERE $versionMatchClause LIMIT 1");
                    $vStmt->execute([$likePattern]);
                    $found = (bool) $vStmt->fetch();
                } catch (PDOException) {
                }
            }
        } else {
            $stmt = $pdo->prepare(
                "SELECT sc.id
                 FROM studio_compliance sc
                 JOIN studios s ON s.id = sc.studio_id
                 WHERE s.merchant_id = ?
                   AND $docMatchClause
                 LIMIT 1"
            );
            $stmt->execute(array_merge([$claims['sub']], $docParams));
            $found = (bool) $stmt->fetch();
            if (!$found) {
                try {
                    $rStmt = $pdo->prepare(
                        "SELECT sdr.id
                         FROM studio_document_reviews sdr
                         JOIN studios s ON s.id = sdr.studio_id
                         WHERE s.merchant_id = ?
                           AND $reviewMatchClause
                         LIMIT 1"
                    );
                    $rStmt->execute([$claims['sub'], $likePattern]);
                    $found = (bool) $rStmt->fetch();
                } catch (PDOException) {
                }
            }
            if (!$found) {
                try {
                    $vStmt = $pdo->prepare(
                        "SELECT sdv.id
                         FROM studio_document_versions sdv
                         JOIN studios s ON s.id = sdv.studio_id
                         WHERE s.merchant_id = ?
                           AND $versionMatchClause
                         LIMIT 1"
                    );
                    $vStmt->execute([$claims['sub'], $likePattern]);
                    $found = (bool) $vStmt->fetch();
                } catch (PDOException) {
                }
            }
        }
        if (!$found) {
            $staffSql = "SELECT st.id FROM staff st JOIN studios s ON s.id=st.studio_id
                         WHERE (st.photo_url LIKE ? ESCAPE '!' OR st.gov_id_doc_url LIKE ? ESCAPE '!')";
            $staffParams = [$likePattern, $likePattern];
            if ($claims['role'] !== 'admin') {
                $staffSql .= ' AND s.merchant_id = ?';
                $staffParams[] = $claims['sub'];
            }
            $staffStmt = $pdo->prepare($staffSql . ' LIMIT 1');
            $staffStmt->execute($staffParams);
            $found = (bool) $staffStmt->fetch();
        }
        if (!$found) {
            errorResponse('KYC document not found', 404);
        }
        $fullPath = $kycDir . DIRECTORY_SEPARATOR . $file;
    } else {
        $fullPath = $publicDir . DIRECTORY_SEPARATOR . $file;
    }

    if (!is_file($fullPath)) {
        errorResponse('Media file not found', 404);
    }

    $ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
    $mimeType = match ($ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'pdf' => 'application/pdf',
        default => 'image/jpeg',
    };
    if (!headers_sent()) {
        if (function_exists('header_remove')) {
            header_remove('Pragma');
        }
        http_response_code(200);
        header('Content-Type: ' . $mimeType);
        header('Content-Length: ' . (string) filesize($fullPath));
        header('Cache-Control: ' . ($scope === 'kyc' ? 'private, no-store' : 'public, max-age=86400'));
    }
    readfile($fullPath);
    exit;
}

try {
    $claims = requireRole(['merchant']);
    $maxJsonBytes = 7340032; // ~7 MB for base64 media payloads
    $binary = null;
    $data = [];

    if (!empty($_FILES['file']) && is_array($_FILES['file']) && ($_FILES['file']['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
        $tmpName = (string) ($_FILES['file']['tmp_name'] ?? '');
        if ($tmpName !== '' && is_uploaded_file($tmpName)) {
            $binary = file_get_contents($tmpName);
        }
        $data = $_POST;
    } elseif (!empty($_FILES['photo']) && is_array($_FILES['photo']) && ($_FILES['photo']['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
        $tmpName = (string) ($_FILES['photo']['tmp_name'] ?? '');
        if ($tmpName !== '' && is_uploaded_file($tmpName)) {
            $binary = file_get_contents($tmpName);
        }
        $data = $_POST;
    } else {
        $body = file_get_contents('php://input', false, null, 0, $maxJsonBytes + 1);
        if ($body === false) {
            $body = '';
        }
        if (strlen($body) > $maxJsonBytes) {
            errorResponse('Media payload too large (max 5 MB file)', 413);
        }
        if (trim($body) !== '') {
            $decodedJson = json_decode($body, true);
            if (json_last_error() !== JSON_ERROR_NONE || !is_array($decodedJson)) {
                errorResponse('Invalid JSON payload', 400);
            }
            $data = array_merge($_GET, $decodedJson);
        } else {
            $data = array_merge($_GET, $_POST);
        }

        $raw = (string) ($data['fileBase64'] ?? $data['photoBase64'] ?? $data['dataUrl'] ?? $data['photo'] ?? '');
        if (str_starts_with($raw, 'data:') && str_contains($raw, ';base64,')) {
            $raw = substr($raw, strpos($raw, ';base64,') + 8);
        }
        $decoded = base64_decode(trim($raw), true);
        if ($decoded !== false) {
            $binary = $decoded;
        }
    }

    $mediaRole = strtolower(trim((string) ($data['mediaRole'] ?? $data['role'] ?? 'slider')));
    if (!in_array($mediaRole, ['cover', 'slider', 'storefront', 'kyc_doc'], true)) {
        errorResponse('Invalid mediaRole (allowed: cover, slider, storefront, kyc_doc)', 422);
    }

    if (!is_string($binary) || $binary === '') {
        errorResponse('Media file is required', 422);
    }
    if (strlen($binary) > 5242880) {
        errorResponse('File must be smaller than 5 MB', 413);
    }

    $ext = null;
    if ($mediaRole === 'kyc_doc' && str_starts_with($binary, '%PDF-')) {
        $ext = 'pdf';
    } else {
        $imageInfo = @getimagesizefromstring($binary);
        if ($imageInfo !== false && isset($imageInfo[2])) {
            $ext = match ($imageInfo[2]) {
                IMAGETYPE_JPEG => 'jpg',
                IMAGETYPE_PNG => 'png',
                IMAGETYPE_WEBP => 'webp',
                default => null,
            };
        }
    }

    if ($ext === null) {
        errorResponse(
            $mediaRole === 'kyc_doc'
                ? 'Only JPEG, PNG, WEBP, or PDF files are supported for KYC documents'
                : 'Only JPEG, PNG, and WEBP images are supported for salon banners',
            422
        );
    }

    $isKyc = $mediaRole === 'kyc_doc';
    $targetDir = $isKyc ? $kycDir : $publicDir;
    if (!is_dir($targetDir) && !mkdir($targetDir, 0755, true) && !is_dir($targetDir)) {
        errorResponse('Unable to prepare media storage directory', 500);
    }

    $safeMerchant = preg_replace('/[^a-zA-Z0-9_-]/', '', (string) $claims['sub']) ?: 'merchant';
    $filename = $safeMerchant . '_' . $mediaRole . '_' . bin2hex(random_bytes(8)) . '.' . $ext;
    $targetPath = $targetDir . DIRECTORY_SEPARATOR . $filename;
    if (file_put_contents($targetPath, $binary) === false) {
        errorResponse('Failed to save uploaded media', 500);
    }

    $publicUrl = studioMediaPublicUrl($filename, $isKyc ? 'kyc' : 'public');
    $categoryTag = isset($data['categoryTag']) && trim((string) $data['categoryTag']) !== ''
        ? truncateText(trim((string) $data['categoryTag']), 60)
        : null;

    successResponse([
        'mediaUrl' => $publicUrl,
        'imageUrl' => $publicUrl,
        'mediaRole' => $mediaRole,
        'categoryTag' => $categoryTag,
    ], 'Media uploaded', 201);
} catch (PDOException $e) {
    databaseErrorResponse($e, 'registration/media');
}
