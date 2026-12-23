<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/bootstrap.php';

/**
 * Extracts and normalizes the Role/Designation field from request data.
 */
function resolveStaffRoleDesignation(array $data, ?string $fallback = null): string
{
    foreach (['roleDesignation', 'role_designation', 'designation', 'role'] as $key) {
        if (array_key_exists($key, $data)) {
            $raw = $data[$key];
            return is_scalar($raw) ? truncateText(trim((string) $raw), 120) : '';
        }
    }
    return $fallback !== null ? truncateText(trim($fallback), 120) : '';
}

/**
 * Ensures staff photo, government ID, and verification note columns exist.
 */
function ensureStaffMediaColumnsExist(PDO $pdo): void
{
    static $checked = false;
    if ($checked) {
        return;
    }
    $checked = true;

    $columns = [
        'photo_url' => 'ALTER TABLE `staff` ADD COLUMN `photo_url` MEDIUMTEXT NULL AFTER `shift_label`',
        'gov_id_type' => 'ALTER TABLE `staff` ADD COLUMN `gov_id_type` VARCHAR(40) NULL AFTER `photo_url`',
        'gov_id_number' => 'ALTER TABLE `staff` ADD COLUMN `gov_id_number` VARCHAR(60) NULL AFTER `gov_id_type`',
        'gov_id_doc_url' => 'ALTER TABLE `staff` ADD COLUMN `gov_id_doc_url` MEDIUMTEXT NULL AFTER `gov_id_number`',
        'id_verification_note' => 'ALTER TABLE `staff` ADD COLUMN `id_verification_note` TEXT NULL AFTER `is_id_verified`',
        'selfie_verification_note' => 'ALTER TABLE `staff` ADD COLUMN `selfie_verification_note` TEXT NULL AFTER `is_selfie_verified`',
    ];

    try {
        $existing = [];
        $stmt = $pdo->query('SHOW COLUMNS FROM `staff`');
        foreach ($stmt->fetchAll() as $col) {
            $existing[strtolower((string) ($col['Field'] ?? ''))] = true;
        }
        foreach ($columns as $name => $alterSql) {
            if (!isset($existing[$name])) {
                $pdo->exec($alterSql);
            }
        }
    } catch (PDOException $e) {
        logServerError('staff/ensureColumns', $e);
    }
}

/** Validate a staff image uploaded through the merchant KYC media endpoint. */
function staffMediaReference(mixed $value, string $merchantId): ?string
{
    if ($value === null || $value === '') {
        return null;
    }
    if (!is_string($value)) {
        errorResponse('Invalid staff image reference', 422);
    }
    $url = trim($value);
    $parts = parse_url($url);
    $query = [];
    if (!is_array($parts) || !isset($parts['query'])) {
        errorResponse('Invalid staff image reference', 422);
    }
    parse_str($parts['query'], $query);
    $file = $query['file'] ?? '';
    $prefix = (preg_replace('/[^a-zA-Z0-9_-]/', '', $merchantId) ?: 'merchant') . '_kyc_doc_';
    if (($query['scope'] ?? '') !== 'kyc' || !is_string($file)
        || !str_starts_with($file, $prefix)
        || preg_match('/^[a-zA-Z0-9_-]+\.(jpg|jpeg|png|webp)$/i', $file) !== 1
        || !is_file(dirname(__DIR__, 2) . '/storage/merchant_kyc/' . $file)) {
        errorResponse('Staff image must be an uploaded JPEG, PNG or WEBP', 422);
    }
    return $url;
}

/**
 * Formats a staff database row into the API payload.
 */
function formatStaffMember(array $r): array
{
    $member = [
        'id' => $r['id'],
        'name' => $r['name'],
        'roleDesignation' => $r['role_designation'] ?? null,
        'specialty' => $r['specialty'],
        'experienceYears' => (int) $r['experience_years'],
        'rating' => (float) $r['rating'],
        'shiftLabel' => $r['shift_label'],
        'photoUrl' => $r['photo_url'] ?? null,
        'govIdType' => $r['gov_id_type'] ?? null,
        'govIdNumber' => $r['gov_id_number'] ?? null,
        'govIdDocUrl' => $r['gov_id_doc_url'] ?? null,
        'isOnFloor' => (bool) $r['is_on_floor'],
        'isIdVerified' => (bool) $r['is_id_verified'],
        'idVerificationNote' => $r['id_verification_note'] ?? null,
        'isSelfieVerified' => (bool) $r['is_selfie_verified'],
        'selfieVerificationNote' => $r['selfie_verification_note'] ?? null,
    ];
    if (array_key_exists('studio_name', $r)) {
        $member['studioName'] = $r['studio_name'];
    }
    return $member;
}
