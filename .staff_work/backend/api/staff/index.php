<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers.php';

$method = requireMethod(['GET', 'POST'], 'Method or resource not allowed', 405);

if ($method === 'POST') {
    $action = strtolower((string) ($_GET['action'] ?? ''));
    if ($action === 'toggle') {
        require __DIR__ . '/toggle.php';
        exit;
    }
    if ($action === 'delete') {
        require __DIR__ . '/delete.php';
        exit;
    }
}

$data = requestData();

try {
    $claims = requireRole($method === 'GET' ? ['merchant', 'admin'] : ['merchant']);
    $pdo = db();

    if ($method === 'GET') {
        if ($claims['role'] === 'admin') {
            $stmt = $pdo->query('SELECT st.*, s.name AS studio_name FROM staff st LEFT JOIN studios s ON s.id=st.studio_id ORDER BY st.created_at DESC');
        } else {
            $stmt = $pdo->prepare('SELECT st.*, s.name AS studio_name FROM staff st JOIN studios s ON s.id=st.studio_id WHERE s.merchant_id=? ORDER BY st.created_at DESC');
            $stmt->execute([$claims['sub']]);
        }
        $rows = $stmt->fetchAll();

        successResponse(array_map('formatStaffMember', $rows));
    }

    $studio = findMerchantStudio($pdo, (string) $claims['sub']);
    if (!$studio) {
        errorResponse('Create a studio first', 404);
    }

    $existingId = trim((string) ($data['id'] ?? $data['staffId'] ?? ''));
    if ($existingId !== '') {
        $check = $pdo->prepare('SELECT * FROM staff WHERE id=? AND studio_id=? LIMIT 1');
        $check->execute([$existingId, $studio['id']]);
        $existing = $check->fetch();
        if (!$existing) {
            errorResponse('Staff member not found', 404);
        }

        $name = array_key_exists('name', $data)
            ? truncateText(trim((string) ($data['name'] ?? '')), 160)
            : (string) ($existing['name'] ?? '');
        if ($name === '') {
            errorResponse('Staff name is required', 422);
        }

        $roleDesignation = resolveStaffRoleDesignation($data, (string) ($existing['role_designation'] ?? ''));
        $specialty = array_key_exists('specialty', $data)
            ? truncateText(trim((string) ($data['specialty'] ?? '')), 120)
            : (string) ($existing['specialty'] ?? '');
        $shiftLabel = array_key_exists('shiftLabel', $data)
            ? truncateText(trim((string) ($data['shiftLabel'] ?? '')), 80)
            : (string) ($existing['shift_label'] ?? '');
        $experienceYears = array_key_exists('experienceYears', $data)
            ? max(0, min(80, (int) $data['experienceYears']))
            : (int) ($existing['experience_years'] ?? 0);
        $rating = array_key_exists('rating', $data)
            ? max(0.0, min(5.0, (float) $data['rating']))
            : (float) ($existing['rating'] ?? 4.8);
        $isOnFloor = array_key_exists('isOnFloor', $data)
            ? (int) (bool) $data['isOnFloor']
            : (int) ($existing['is_on_floor'] ?? 1);
        $photo = array_key_exists('photoUrl', $data)
            ? staffMediaReference($data['photoUrl'], (string) $claims['sub']) : ($existing['photo_url'] ?? null);
        $document = array_key_exists('govIdDocUrl', $data)
            ? staffMediaReference($data['govIdDocUrl'], (string) $claims['sub']) : ($existing['gov_id_doc_url'] ?? null);
        $idType = array_key_exists('govIdType', $data)
            ? truncateText(trim((string) $data['govIdType']), 40) : ($existing['gov_id_type'] ?? null);
        $idNumber = array_key_exists('govIdNumber', $data)
            ? truncateText(trim((string) $data['govIdNumber']), 60) : ($existing['gov_id_number'] ?? null);
        $idChanged = $document !== ($existing['gov_id_doc_url'] ?? null)
            || $idType !== ($existing['gov_id_type'] ?? null) || $idNumber !== ($existing['gov_id_number'] ?? null);
        $photoChanged = $photo !== ($existing['photo_url'] ?? null);
        $isIdVerified = $idChanged ? 0 : (int) $existing['is_id_verified'];
        $isSelfieVerified = $photoChanged ? 0 : (int) $existing['is_selfie_verified'];
        $idNote = $idChanged ? null : ($existing['id_verification_note'] ?? null);
        $photoNote = $photoChanged ? null : ($existing['selfie_verification_note'] ?? null);

        $pdo->prepare('UPDATE staff SET name=?,role_designation=?,specialty=?,experience_years=?,rating=?,shift_label=?,is_on_floor=?,is_id_verified=?,is_selfie_verified=?,photo_url=?,gov_id_type=?,gov_id_number=?,gov_id_doc_url=?,id_verification_note=?,selfie_verification_note=? WHERE id=? AND studio_id=?')
            ->execute([
                $name,
                $roleDesignation !== '' ? $roleDesignation : null,
                $specialty !== '' ? $specialty : null,
                $experienceYears,
                $rating,
                $shiftLabel !== '' ? $shiftLabel : null,
                $isOnFloor,
                $isIdVerified,
                $isSelfieVerified,
                $photo, $idType, $idNumber, $document, $idNote, $photoNote,
                $existingId,
                $studio['id'],
            ]);

        $q = $pdo->prepare('SELECT * FROM staff WHERE id=? LIMIT 1');
        $q->execute([$existingId]);
        successResponse(formatStaffMember($q->fetch()), 'Staff updated');
    }

    $name = truncateText(trim((string) ($data['name'] ?? '')), 160);
    if ($name === '') {
        errorResponse('Staff name is required', 422);
    }

    $experienceYears = max(0, min(80, (int) ($data['experienceYears'] ?? 0)));
    $rating = max(0.0, min(5.0, (float) ($data['rating'] ?? 4.8)));
    $roleDesignation = resolveStaffRoleDesignation($data);
    $specialty = isset($data['specialty']) ? truncateText(trim((string) $data['specialty']), 120) : null;
    $shiftLabel = isset($data['shiftLabel']) ? truncateText(trim((string) $data['shiftLabel']), 80) : null;

    $photo = staffMediaReference($data['photoUrl'] ?? null, (string) $claims['sub']);
    $document = staffMediaReference($data['govIdDocUrl'] ?? null, (string) $claims['sub']);
    $idType = truncateText(trim((string) ($data['govIdType'] ?? '')), 40) ?: null;
    $idNumber = truncateText(trim((string) ($data['govIdNumber'] ?? '')), 60) ?: null;
    $id = uuid();
    $pdo->prepare('INSERT INTO staff (id,studio_id,name,role_designation,specialty,experience_years,rating,shift_label,is_on_floor,is_id_verified,is_selfie_verified,photo_url,gov_id_type,gov_id_number,gov_id_doc_url) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)')
        ->execute([
            $id,
            $studio['id'],
            $name,
            $roleDesignation !== '' ? $roleDesignation : null,
            $specialty !== '' ? $specialty : null,
            $experienceYears,
            $rating,
            $shiftLabel !== '' ? $shiftLabel : null,
            (int) (bool) ($data['isOnFloor'] ?? 1),
            0,
            0,
            $photo, $idType, $idNumber, $document,
        ]);

    $q = $pdo->prepare('SELECT * FROM staff WHERE id=? LIMIT 1');
    $q->execute([$id]);
    successResponse(formatStaffMember($q->fetch()), 'Staff added', 201);
} catch (PDOException $e) {
    databaseErrorResponse($e, 'staff/index');
}
