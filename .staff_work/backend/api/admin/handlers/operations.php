<?php

declare(strict_types=1);

adminGuardDirectAccess();

require_once dirname(__DIR__, 2) . '/bookings/helpers.php';
require_once dirname(__DIR__, 2) . '/services/helpers.php';
require_once dirname(__DIR__, 2) . '/staff/helpers.php';

/**
 * Handles GET, POST, PUT, PATCH, and DELETE for /admin/bookings.
 *
 * @param array<string, mixed> $data
 */
function handleAdminBookings(PDO $pdo, string $method, array $data): void
{
    [$limit, $offset] = adminListWindow();
    $search = trim((string) ($_GET['search'] ?? ''));
    $status = strtolower(trim((string) ($_GET['status'] ?? '')));
    $studioIdFilter = trim((string) ($_GET['studioId'] ?? ''));
    $customerIdFilter = trim((string) ($_GET['customerId'] ?? ''));
    $id = trim((string) ($_GET['id'] ?? ''));
    $window = ' LIMIT ? OFFSET ?';

    if ($method === 'GET') {
        $params = [];
        $where = adminSearchClause(
            ['b.booking_code', 'b.customer_name', 'b.service_name', 'b.barber_name', 's.name', 'u.email', 'u.phone_number'],
            $search,
            $params
        );
        if ($status !== '') {
            if (!in_array($status, ['upcoming', 'live', 'completed', 'cancelled'], true)) {
                errorResponse('Booking status filter must be upcoming, live, completed, or cancelled', 422);
            }
            $where .= ' AND b.status = ?';
            $params[] = $status;
        }
        if ($studioIdFilter !== '') {
            $where .= ' AND b.studio_id = ?';
            $params[] = $studioIdFilter;
        }
        if ($customerIdFilter !== '') {
            $where .= ' AND b.customer_id = ?';
            $params[] = $customerIdFilter;
        }
        if ($id !== '') {
            $clean = ltrim($id, '#');
            $where .= ' AND (b.id = ? OR b.booking_code = ? OR b.booking_code = ?)';
            $params[] = $id;
            $params[] = $clean;
            $params[] = '#' . $clean;
        }

        $stmt = $pdo->prepare(
            "SELECT b.*, s.name AS studio_name, s.image_asset, COALESCE(b.duration_minutes, sv.duration_minutes) AS total_minutes,
                    u.email AS customer_email, u.phone_number AS customer_phone
             FROM bookings b
             LEFT JOIN studios s ON s.id = b.studio_id
             LEFT JOIN services sv ON sv.id = b.service_id
             LEFT JOIN users u ON u.id = b.customer_id
             WHERE 1=1{$where}
             ORDER BY b.created_at DESC{$window}"
        );
        adminExecutePaged($stmt, $params, $limit, $offset);
        $rows = array_map(static function (array $r): array {
            $item = bookingToJson($r, true);
            $item['customerId'] = $r['customer_id'];
            $item['staffId'] = $r['staff_id'];
            $item['customerEmail'] = $r['customer_email'];
            $item['customerPhoneNumber'] = $r['customer_phone'];
            $item['createdAt'] = $r['created_at'];
            $item['updatedAt'] = $r['updated_at'];
            return $item;
        }, $stmt->fetchAll());
        successResponse($rows);
    }

    if (in_array($method, ['POST', 'PUT', 'PATCH'], true)) {
        $idOrCode = adminRequireRecordId($data, 'Booking ID', ['bookingId']);
        $booking = fetchBookingRow($pdo, $idOrCode);
        if (!$booking) {
            errorResponse('Booking not found', 404);
        }

        $action = strtolower(str_replace('_', '-', trim((string) ($data['action'] ?? ''))));
        $bookingId = (string) $booking['id'];

        if ($action === 'cancel') {
            if ($booking['status'] === 'completed') {
                errorResponse('Completed bookings cannot be cancelled', 409);
            }
            $reason = truncateText(trim((string) ($data['reason'] ?? $data['cancelReason'] ?? '')), 255);
            $pdo->prepare("UPDATE bookings SET status = 'cancelled', cancel_reason = ?, remaining_seconds = 0 WHERE id = ?")
                ->execute([$reason !== '' ? $reason : null, $bookingId]);
            successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking cancelled');
        }

        if ($action === 'start') {
            if (in_array($booking['status'], ['completed', 'cancelled'], true)) {
                errorResponse('Cannot start a completed or cancelled session', 409);
            }
            $defaultRemaining = isset($booking['total_minutes']) ? ((int) $booking['total_minutes'] * 60) : null;
            $remainingInput = $data['remainingSeconds'] ?? $defaultRemaining;
            if (!is_numeric($remainingInput)) {
                errorResponse('A service duration or remainingSeconds value is required', 422);
            }
            $remaining = max(60, min(86400, (int) $remainingInput));
            $chairInput = $data['chairLabel'] ?? $booking['chair_label'] ?? null;
            $chairLabel = $chairInput === null ? null : truncateText(trim((string) $chairInput), 40);
            $chairLabel = $chairLabel !== '' ? $chairLabel : null;
            $pdo->prepare("UPDATE bookings SET status = 'live', chair_label = ?, remaining_seconds = ? WHERE id = ?")
                ->execute([$chairLabel, $remaining, $bookingId]);
            successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking session started');
        }

        if ($action === 'end') {
            if ($booking['status'] === 'cancelled') {
                errorResponse('Cancelled bookings cannot be completed', 409);
            }
            $pdo->prepare("UPDATE bookings SET status = 'completed', remaining_seconds = 0 WHERE id = ?")
                ->execute([$bookingId]);
            successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking session completed');
        }

        if ($action === 'reschedule') {
            if (in_array($booking['status'], ['completed', 'cancelled'], true)) {
                errorResponse('Only upcoming or live bookings can be rescheduled', 409);
            }
            $dateLabel = truncateText(trim((string) ($data['dateLabel'] ?? '')), 80);
            $timeSlot = truncateText(trim((string) ($data['timeSlot'] ?? '')), 40);
            if ($dateLabel === '' || $timeSlot === '') {
                errorResponse('dateLabel and timeSlot are required to reschedule', 422);
            }
            $dateTimeLabel = truncateText(trim("$dateLabel - $timeSlot", ' -'), 160);
            $pdo->prepare('UPDATE bookings SET date_label = ?, time_slot = ?, date_time_label = ? WHERE id = ?')
                ->execute([$dateLabel, $timeSlot, $dateTimeLabel, $bookingId]);
            successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking rescheduled');
        }

        if ($action === 'remind') {
            $nextRemind = (array_key_exists('remindMe', $data) || array_key_exists('remind_me', $data))
                ? (int) adminBoolParam($data, ['remindMe', 'remind_me'], true)
                : (int) !((bool) $booking['remind_me']);
            $pdo->prepare('UPDATE bookings SET remind_me = ? WHERE id = ?')->execute([$nextRemind, $bookingId]);
            successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking reminder updated');
        }

        $serviceName = array_key_exists('serviceName', $data)
            ? truncateText(trim((string) $data['serviceName']), 160)
            : (string) ($booking['service_name'] ?? '');
        $barberName = array_key_exists('barberName', $data)
            ? truncateText(trim((string) $data['barberName']), 160)
            : (string) ($booking['barber_name'] ?? '');
        $price = array_key_exists('price', $data) ? (float) $data['price'] : (float) $booking['price'];
        if ($serviceName === '' || $barberName === '' || $price < 0 || $price > 1000000) {
            errorResponse('Valid serviceName, barberName, and price are required', 422);
        }

        $nextStatus = array_key_exists('status', $data)
            ? strtolower(trim((string) $data['status']))
            : (string) $booking['status'];
        if (!in_array($nextStatus, ['upcoming', 'live', 'completed', 'cancelled'], true)) {
            errorResponse('Booking status must be upcoming, live, completed, or cancelled', 422);
        }

        $dateLabel = array_key_exists('dateLabel', $data)
            ? truncateText(trim((string) $data['dateLabel']), 80)
            : (string) ($booking['date_label'] ?? '');
        $timeSlot = array_key_exists('timeSlot', $data)
            ? truncateText(trim((string) $data['timeSlot']), 40)
            : (string) ($booking['time_slot'] ?? '');
        $dateTimeLabel = (array_key_exists('dateLabel', $data) || array_key_exists('timeSlot', $data))
            ? truncateText(trim("$dateLabel - $timeSlot", ' -'), 160)
            : (string) ($booking['date_time_label'] ?? '');
        $chairLabel = array_key_exists('chairLabel', $data)
            ? truncateText(trim((string) $data['chairLabel']), 40)
            : (string) ($booking['chair_label'] ?? '');
        $isPrepaid = (int) adminBoolParam($data, ['isPrepaid', 'is_prepaid'], (bool) $booking['is_prepaid']);
        $cancelReason = array_key_exists('cancelReason', $data) || array_key_exists('reason', $data)
            ? truncateText(trim((string) ($data['cancelReason'] ?? $data['reason'] ?? '')), 255)
            : (string) ($booking['cancel_reason'] ?? '');
        $remaining = in_array($nextStatus, ['completed', 'cancelled'], true)
            ? 0
            : (array_key_exists('remainingSeconds', $data)
                ? max(0, min(86400, (int) $data['remainingSeconds']))
                : (int) $booking['remaining_seconds']);

        $pdo->prepare(
            "UPDATE bookings
             SET service_name = ?, barber_name = ?, price = ?, status = ?,
                 date_label = NULLIF(?, ''), time_slot = NULLIF(?, ''), date_time_label = NULLIF(?, ''),
                 chair_label = NULLIF(?, ''), is_prepaid = ?, remaining_seconds = ?,
                 cancel_reason = NULLIF(?, '')
             WHERE id = ?"
        )->execute([
            $serviceName,
            $barberName,
            $price,
            $nextStatus,
            $dateLabel,
            $timeSlot,
            $dateTimeLabel,
            $chairLabel,
            $isPrepaid,
            $remaining,
            $nextStatus === 'cancelled' ? $cancelReason : '',
            $bookingId,
        ]);
        successResponse(bookingToJson(fetchBookingRow($pdo, $bookingId), true), 'Booking updated');
    }

    if ($method === 'DELETE') {
        $idOrCode = adminRequireRecordId($data, 'Booking ID', ['bookingId']);
        $booking = fetchBookingRow($pdo, $idOrCode);
        if (!$booking) {
            errorResponse('Booking not found', 404);
        }
        $pdo->prepare('DELETE FROM bookings WHERE id = ?')->execute([$booking['id']]);
        successResponse(['id' => $booking['id']], 'Booking deleted');
    }

    errorResponse('Method not allowed for bookings', 405);
}

/**
 * Handles GET, POST, PUT, PATCH, and DELETE for /admin/services.
 *
 * @param array<string, mixed> $data
 */
function handleAdminServices(PDO $pdo, string $method, array $data): void
{
    [$limit, $offset] = adminListWindow();
    $search = trim((string) ($_GET['search'] ?? ''));
    $status = strtolower(trim((string) ($_GET['status'] ?? '')));
    $studioIdFilter = trim((string) ($_GET['studioId'] ?? ''));
    $targetGenderFilter = strtolower(trim((string) ($_GET['targetGender'] ?? '')));
    $id = trim((string) ($_GET['id'] ?? ''));
    $window = ' LIMIT ? OFFSET ?';

    if ($method === 'GET') {
        $params = [];
        $where = adminSearchClause(['sv.name', 'sv.category', 'sv.description', 's.name'], $search, $params);
        if ($status === 'active') {
            $where .= ' AND sv.is_active = 1';
        } elseif ($status === 'inactive') {
            $where .= ' AND sv.is_active = 0';
        }
        if ($studioIdFilter !== '') {
            $where .= ' AND sv.studio_id = ?';
            $params[] = $studioIdFilter;
        }
        if (in_array($targetGenderFilter, ['men', 'women', 'unisex'], true)) {
            $where .= ' AND sv.target_gender = ?';
            $params[] = $targetGenderFilter;
        }
        if ($id !== '') {
            $where .= ' AND sv.id = ?';
            $params[] = $id;
        }

        $stmt = $pdo->prepare(
            "SELECT sv.*, s.name AS studio_name
             FROM services sv
             LEFT JOIN studios s ON s.id = sv.studio_id
             WHERE 1=1{$where}
             ORDER BY sv.created_at DESC{$window}"
        );
        adminExecutePaged($stmt, $params, $limit, $offset);
        $rows = array_map(static function (array $r): array {
            $item = formatServiceItem($r);
            $item['studioId'] = $r['studio_id'];
            $item['createdAt'] = $r['created_at'];
            $item['updatedAt'] = $r['updated_at'];
            return $item;
        }, $stmt->fetchAll());
        successResponse($rows);
    }

    if (in_array($method, ['POST', 'PUT', 'PATCH'], true)) {
        $action = strtolower(str_replace('_', '-', trim((string) ($data['action'] ?? ''))));

        if ($action === 'toggle') {
            $serviceId = adminRequireRecordId($data, 'Service ID', ['serviceId']);
            $q = $pdo->prepare('SELECT sv.*, s.name AS studio_name FROM services sv LEFT JOIN studios s ON s.id = sv.studio_id WHERE sv.id = ? LIMIT 1');
            $q->execute([$serviceId]);
            $existing = $q->fetch();
            if (!$existing) {
                errorResponse('Service not found', 404);
            }
            $nextActive = (array_key_exists('isActive', $data) || array_key_exists('is_active', $data))
                ? (int) adminBoolParam($data, ['isActive', 'is_active'], true)
                : (int) !((bool) $existing['is_active']);
            $pdo->prepare('UPDATE services SET is_active = ? WHERE id = ?')->execute([$nextActive, $serviceId]);
            $q->execute([$serviceId]);
            $row = $q->fetch();
            $item = formatServiceItem($row);
            $item['studioId'] = $row['studio_id'];
            successResponse($item, 'Service status updated');
        }

        if ($action === 'delete') {
            $serviceId = adminRequireRecordId($data, 'Service ID', ['serviceId']);
            $stmt = $pdo->prepare('DELETE FROM services WHERE id = ?');
            $stmt->execute([$serviceId]);
            if ($stmt->rowCount() === 0) {
                errorResponse('Service not found', 404);
            }
            successResponse(['id' => $serviceId], 'Service deleted');
        }

        $serviceId = trim((string) ($data['id'] ?? $data['serviceId'] ?? $_GET['id'] ?? ''));
        $isUpdate = $serviceId !== '' || in_array($method, ['PUT', 'PATCH'], true);
        if ($isUpdate && $serviceId === '') {
            errorResponse('Service ID is required for update', 422);
        }

        $existing = null;
        if ($isUpdate) {
            $check = $pdo->prepare('SELECT * FROM services WHERE id = ? LIMIT 1');
            $check->execute([$serviceId]);
            $existing = $check->fetch();
            if (!$existing) {
                errorResponse('Service not found', 404);
            }
        }

        $studioId = array_key_exists('studioId', $data)
            ? trim((string) $data['studioId'])
            : (string) ($existing['studio_id'] ?? '');
        if ($studioId === '') {
            errorResponse('studioId is required', 422);
        }
        $studioCheck = $pdo->prepare('SELECT id FROM studios WHERE id = ? LIMIT 1');
        $studioCheck->execute([$studioId]);
        if (!$studioCheck->fetch()) {
            errorResponse('Studio not found', 404);
        }

        $name = array_key_exists('name', $data)
            ? truncateText(trim((string) $data['name']), 160)
            : (string) ($existing['name'] ?? '');
        $price = array_key_exists('price', $data) ? (float) $data['price'] : (float) ($existing['price'] ?? 0);
        $durationMinutes = array_key_exists('durationMinutes', $data)
            ? (int) $data['durationMinutes']
            : (int) ($existing['duration_minutes'] ?? 0);
        if ($name === '' || $price <= 0 || $price > 1000000 || $durationMinutes <= 0 || $durationMinutes > 480) {
            errorResponse('Service name, valid price (> 0), and duration (1-480 min) are required', 422);
        }

        $category = array_key_exists('category', $data)
            ? truncateText(trim((string) ($data['category'] ?? '')), 80)
            : (string) ($existing['category'] ?? '');
        $description = array_key_exists('description', $data)
            ? truncateText(trim((string) ($data['description'] ?? '')), 2000)
            : (string) ($existing['description'] ?? '');
        $rawGender = strtolower(trim((string) ($data['targetGender'] ?? $data['target_gender'] ?? ($existing['target_gender'] ?? 'unisex'))));
        $targetGender = in_array($rawGender, ['men', 'women', 'unisex'], true) ? $rawGender : 'unisex';
        $isActive = (int) adminBoolParam($data, ['isActive', 'is_active'], $isUpdate ? (bool) $existing['is_active'] : true);

        if ($isUpdate) {
            $pdo->prepare(
                "UPDATE services
                 SET studio_id = ?, name = ?, category = NULLIF(?, ''), target_gender = ?,
                     duration_minutes = ?, price = ?, description = NULLIF(?, ''), is_active = ?
                 WHERE id = ?"
            )->execute([$studioId, $name, $category, $targetGender, $durationMinutes, $price, $description, $isActive, $serviceId]);
            $q = $pdo->prepare('SELECT sv.*, s.name AS studio_name FROM services sv LEFT JOIN studios s ON s.id = sv.studio_id WHERE sv.id = ? LIMIT 1');
            $q->execute([$serviceId]);
            $row = $q->fetch();
            $item = formatServiceItem($row);
            $item['studioId'] = $row['studio_id'];
            successResponse($item, 'Service updated');
        }

        $newId = uuid();
        $pdo->prepare(
            "INSERT INTO services (id, studio_id, name, category, target_gender, duration_minutes, price, description, is_active)
             VALUES (?, ?, ?, NULLIF(?, ''), ?, ?, ?, NULLIF(?, ''), ?)"
        )->execute([$newId, $studioId, $name, $category, $targetGender, $durationMinutes, $price, $description, $isActive]);
        $q = $pdo->prepare('SELECT sv.*, s.name AS studio_name FROM services sv LEFT JOIN studios s ON s.id = sv.studio_id WHERE sv.id = ? LIMIT 1');
        $q->execute([$newId]);
        $row = $q->fetch();
        $item = formatServiceItem($row);
        $item['studioId'] = $row['studio_id'];
        successResponse($item, 'Service created', 201);
    }

    if ($method === 'DELETE') {
        $serviceId = adminRequireRecordId($data, 'Service ID', ['serviceId']);
        $stmt = $pdo->prepare('DELETE FROM services WHERE id = ?');
        $stmt->execute([$serviceId]);
        if ($stmt->rowCount() === 0) {
            errorResponse('Service not found', 404);
        }
        successResponse(['id' => $serviceId], 'Service deleted');
    }

    errorResponse('Method not allowed for services', 405);
}

/**
 * Handles GET, POST, PUT, PATCH, and DELETE for /admin/staff.
 *
 * @param array<string, mixed> $data
 */
function handleAdminStaff(PDO $pdo, string $method, array $data): void
{
    [$limit, $offset] = adminListWindow();
    $search = trim((string) ($_GET['search'] ?? ''));
    $status = strtolower(trim((string) ($_GET['status'] ?? '')));
    $studioIdFilter = trim((string) ($_GET['studioId'] ?? ''));
    $id = trim((string) ($_GET['id'] ?? ''));
    $window = ' LIMIT ? OFFSET ?';

    if ($method === 'GET') {
        $params = [];
        $where = adminSearchClause(['st.name', 'st.role_designation', 'st.specialty', 'st.shift_label', 's.name'], $search, $params);
        if ($status === 'on_floor' || $status === 'on-floor') {
            $where .= ' AND st.is_on_floor = 1';
        } elseif ($status === 'off_floor' || $status === 'off-floor') {
            $where .= ' AND st.is_on_floor = 0';
        } elseif ($status === 'verified') {
            $where .= ' AND st.is_id_verified = 1 AND st.is_selfie_verified = 1';
        } elseif ($status === 'unverified') {
            $where .= ' AND (st.is_id_verified = 0 OR st.is_selfie_verified = 0)';
        }
        if ($studioIdFilter !== '') {
            $where .= ' AND st.studio_id = ?';
            $params[] = $studioIdFilter;
        }
        if ($id !== '') {
            $where .= ' AND st.id = ?';
            $params[] = $id;
        }

        $stmt = $pdo->prepare(
            "SELECT st.*, s.name AS studio_name
             FROM staff st
             LEFT JOIN studios s ON s.id = st.studio_id
             WHERE 1=1{$where}
             ORDER BY st.created_at DESC{$window}"
        );
        adminExecutePaged($stmt, $params, $limit, $offset);
        $rows = array_map(static function (array $r): array {
            $item = formatStaffMember($r);
            $item['studioId'] = $r['studio_id'];
            $item['createdAt'] = $r['created_at'];
            $item['updatedAt'] = $r['updated_at'];
            return $item;
        }, $stmt->fetchAll());
        successResponse($rows);
    }

    if (in_array($method, ['POST', 'PUT', 'PATCH'], true)) {
        $action = strtolower(str_replace('_', '-', trim((string) ($data['action'] ?? ''))));

        if ($action === 'toggle') {
            $staffId = adminRequireRecordId($data, 'Staff ID', ['staffId']);
            $q = $pdo->prepare('SELECT st.*, s.name AS studio_name FROM staff st LEFT JOIN studios s ON s.id = st.studio_id WHERE st.id = ? LIMIT 1');
            $q->execute([$staffId]);
            $existing = $q->fetch();
            if (!$existing) {
                errorResponse('Staff member not found', 404);
            }
            $nextFloor = (array_key_exists('isOnFloor', $data) || array_key_exists('is_on_floor', $data))
                ? (int) adminBoolParam($data, ['isOnFloor', 'is_on_floor'], true)
                : (int) !((bool) $existing['is_on_floor']);
            $pdo->prepare('UPDATE staff SET is_on_floor = ? WHERE id = ?')->execute([$nextFloor, $staffId]);
            $q->execute([$staffId]);
            $row = $q->fetch();
            $item = formatStaffMember($row);
            $item['studioId'] = $row['studio_id'];
            successResponse($item, 'Staff floor status updated');
        }

        if ($action === 'verify') {
            $staffId = adminRequireRecordId($data, 'Staff ID', ['staffId']);
            $q = $pdo->prepare('SELECT st.*, s.name AS studio_name FROM staff st LEFT JOIN studios s ON s.id = st.studio_id WHERE st.id = ? LIMIT 1');
            $q->execute([$staffId]);
            $existing = $q->fetch();
            if (!$existing) {
                errorResponse('Staff member not found', 404);
            }
            $idVerified = (int) adminBoolParam($data, ['isIdVerified', 'is_id_verified'], (bool) $existing['is_id_verified']);
            $selfieVerified = (int) adminBoolParam($data, ['isSelfieVerified', 'is_selfie_verified'], (bool) $existing['is_selfie_verified']);
            if ($idVerified && empty($existing['gov_id_doc_url'])) {
                errorResponse('Upload a government ID before approving it', 422);
            }
            if ($selfieVerified && empty($existing['photo_url'])) {
                errorResponse('Upload a staff photo before approving it', 422);
            }
            $idNote = array_key_exists('idVerificationNote', $data)
                ? truncateText(trim((string) $data['idVerificationNote']), 1000) : ($existing['id_verification_note'] ?? null);
            $photoNote = array_key_exists('selfieVerificationNote', $data)
                ? truncateText(trim((string) $data['selfieVerificationNote']), 1000) : ($existing['selfie_verification_note'] ?? null);
            $pdo->prepare('UPDATE staff SET is_id_verified = ?, is_selfie_verified = ?, id_verification_note = ?, selfie_verification_note = ? WHERE id = ?')
                ->execute([$idVerified, $selfieVerified, $idNote, $photoNote, $staffId]);
            $q->execute([$staffId]);
            $row = $q->fetch();
            $item = formatStaffMember($row);
            $item['studioId'] = $row['studio_id'];
            successResponse($item, 'Staff verification updated');
        }

        if ($action === 'delete') {
            $staffId = adminRequireRecordId($data, 'Staff ID', ['staffId']);
            $stmt = $pdo->prepare('DELETE FROM staff WHERE id = ?');
            $stmt->execute([$staffId]);
            if ($stmt->rowCount() === 0) {
                errorResponse('Staff member not found', 404);
            }
            successResponse(['id' => $staffId], 'Staff member deleted');
        }

        $staffId = trim((string) ($data['id'] ?? $data['staffId'] ?? $_GET['id'] ?? ''));
        $isUpdate = $staffId !== '' || in_array($method, ['PUT', 'PATCH'], true);
        if ($isUpdate && $staffId === '') {
            errorResponse('Staff ID is required for update', 422);
        }

        $existing = null;
        if ($isUpdate) {
            $check = $pdo->prepare('SELECT * FROM staff WHERE id = ? LIMIT 1');
            $check->execute([$staffId]);
            $existing = $check->fetch();
            if (!$existing) {
                errorResponse('Staff member not found', 404);
            }
        }

        $studioId = array_key_exists('studioId', $data)
            ? trim((string) $data['studioId'])
            : (string) ($existing['studio_id'] ?? '');
        if ($studioId === '') {
            errorResponse('studioId is required', 422);
        }
        $studioCheck = $pdo->prepare('SELECT id FROM studios WHERE id = ? LIMIT 1');
        $studioCheck->execute([$studioId]);
        if (!$studioCheck->fetch()) {
            errorResponse('Studio not found', 404);
        }

        $name = array_key_exists('name', $data)
            ? truncateText(trim((string) $data['name']), 160)
            : (string) ($existing['name'] ?? '');
        if ($name === '') {
            errorResponse('Staff name is required', 422);
        }

        $roleDesignation = resolveStaffRoleDesignation($data, $isUpdate ? (string) ($existing['role_designation'] ?? '') : '');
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
        $isOnFloor = (int) adminBoolParam($data, ['isOnFloor', 'is_on_floor'], $isUpdate ? (bool) $existing['is_on_floor'] : true);
        $isIdVerified = $isUpdate ? (int) $existing['is_id_verified'] : 0;
        $isSelfieVerified = $isUpdate ? (int) $existing['is_selfie_verified'] : 0;

        if ($isUpdate) {
            $pdo->prepare(
                "UPDATE staff
                 SET studio_id = ?, name = ?, role_designation = NULLIF(?, ''), specialty = NULLIF(?, ''),
                     experience_years = ?, rating = ?, shift_label = NULLIF(?, ''), is_on_floor = ?,
                     is_id_verified = ?, is_selfie_verified = ?
                 WHERE id = ?"
            )->execute([
                $studioId,
                $name,
                $roleDesignation,
                $specialty,
                $experienceYears,
                $rating,
                $shiftLabel,
                $isOnFloor,
                $isIdVerified,
                $isSelfieVerified,
                $staffId,
            ]);
            $q = $pdo->prepare('SELECT st.*, s.name AS studio_name FROM staff st LEFT JOIN studios s ON s.id = st.studio_id WHERE st.id = ? LIMIT 1');
            $q->execute([$staffId]);
            $row = $q->fetch();
            $item = formatStaffMember($row);
            $item['studioId'] = $row['studio_id'];
            successResponse($item, 'Staff member updated');
        }

        $newId = uuid();
        $pdo->prepare(
            "INSERT INTO staff (id, studio_id, name, role_designation, specialty, experience_years, rating, shift_label, is_on_floor, is_id_verified, is_selfie_verified)
             VALUES (?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), ?, ?, NULLIF(?, ''), ?, ?, ?)"
        )->execute([
            $newId,
            $studioId,
            $name,
            $roleDesignation,
            $specialty,
            $experienceYears,
            $rating,
            $shiftLabel,
            $isOnFloor,
            $isIdVerified,
            $isSelfieVerified,
        ]);
        $q = $pdo->prepare('SELECT st.*, s.name AS studio_name FROM staff st LEFT JOIN studios s ON s.id = st.studio_id WHERE st.id = ? LIMIT 1');
        $q->execute([$newId]);
        $row = $q->fetch();
        $item = formatStaffMember($row);
        $item['studioId'] = $row['studio_id'];
        successResponse($item, 'Staff member created', 201);
    }

    if ($method === 'DELETE') {
        $staffId = adminRequireRecordId($data, 'Staff ID', ['staffId']);
        $stmt = $pdo->prepare('DELETE FROM staff WHERE id = ?');
        $stmt->execute([$staffId]);
        if ($stmt->rowCount() === 0) {
            errorResponse('Staff member not found', 404);
        }
        successResponse(['id' => $staffId], 'Staff member deleted');
    }

    errorResponse('Method not allowed for staff', 405);
}

/**
 * Handles GET, POST, PUT, PATCH, and DELETE for /admin/notifications.
 *
 * @param array<string, mixed> $data
 */
function handleAdminNotifications(PDO $pdo, string $method, array $data, array $claims): void
{
    [$limit, $offset] = adminListWindow();
    $search = trim((string) ($_GET['search'] ?? ''));
    $status = strtolower(trim((string) ($_GET['status'] ?? '')));
    $roleFilter = strtolower(trim((string) ($_GET['role'] ?? '')));
    $id = trim((string) ($_GET['id'] ?? ''));
    $window = ' LIMIT ? OFFSET ?';

    if ($method === 'GET') {
        $params = [];
        $where = adminSearchClause(['n.title', 'n.message', 'n.type', 'u.name', 'u.email'], $search, $params);
        if ($status === 'read') {
            $where .= ' AND n.is_read = 1';
        } elseif ($status === 'unread') {
            $where .= ' AND n.is_read = 0';
        }
        if ($roleFilter !== '') {
            if (!in_array($roleFilter, ['consumer', 'merchant', 'admin'], true)) {
                errorResponse('Role filter must be consumer, merchant, or admin', 422);
            }
            $where .= ' AND n.role = ?';
            $params[] = $roleFilter;
        }
        if ($id !== '') {
            $where .= ' AND n.id = ?';
            $params[] = $id;
        }

        $stmt = $pdo->prepare(
            "SELECT n.*, u.name AS user_name, u.email AS user_email
             FROM notifications n
             LEFT JOIN users u ON u.id = n.user_id
             WHERE 1=1{$where}
             ORDER BY n.created_at DESC{$window}"
        );
        adminExecutePaged($stmt, $params, $limit, $offset);
        $rows = array_map(static fn(array $r): array => [
            'id' => $r['id'],
            'userId' => $r['user_id'],
            'userName' => $r['user_name'],
            'userEmail' => $r['user_email'],
            'role' => $r['role'],
            'title' => $r['title'],
            'message' => $r['message'],
            'type' => $r['type'],
            'timeAgo' => $r['time_ago'],
            'targetRoute' => $r['target_route'],
            'isRead' => (bool) $r['is_read'],
            'createdAt' => $r['created_at'],
        ], $stmt->fetchAll());
        successResponse($rows);
    }

    if (in_array($method, ['POST', 'PUT', 'PATCH'], true)) {
        $action = strtolower(str_replace('_', '-', trim((string) ($data['action'] ?? ''))));

        if ($action === 'mark-read') {
            $notifId = adminRequireRecordId($data, 'Notification ID', ['notificationId']);
            $stmt = $pdo->prepare('UPDATE notifications SET is_read = 1 WHERE id = ?');
            $stmt->execute([$notifId]);
            if ($stmt->rowCount() === 0) {
                $check = $pdo->prepare('SELECT id FROM notifications WHERE id = ? LIMIT 1');
                $check->execute([$notifId]);
                if (!$check->fetch()) {
                    errorResponse('Notification not found', 404);
                }
            }
            successResponse(['id' => $notifId, 'isRead' => true], 'Notification marked read');
        }

        if ($action === 'mark-all-read') {
            $targetRole = strtolower(trim((string) ($data['role'] ?? 'admin')));
            if (!in_array($targetRole, ['consumer', 'merchant', 'admin', 'all'], true)) {
                errorResponse('Role must be consumer, merchant, admin, or all', 422);
            }
            if ($targetRole === 'all') {
                $pdo->exec('UPDATE notifications SET is_read = 1');
            } else {
                $pdo->prepare('UPDATE notifications SET is_read = 1 WHERE role = ?')->execute([$targetRole]);
            }
            successResponse(['role' => $targetRole], 'Notifications marked read');
        }

        $targetRole = strtolower(trim((string) ($data['role'] ?? 'consumer')));
        if (!in_array($targetRole, ['consumer', 'merchant', 'admin'], true)) {
            errorResponse('Target role must be consumer, merchant, or admin', 422);
        }

        $title = truncateText(trim((string) ($data['title'] ?? '')), 160);
        if ($title === '') {
            errorResponse('Notification title is required', 422);
        }

        $userId = trim((string) ($data['userId'] ?? ''));
        if ($userId !== '') {
            $uStmt = $pdo->prepare('SELECT id, role FROM users WHERE id = ? LIMIT 1');
            $uStmt->execute([$userId]);
            $targetUser = $uStmt->fetch();
            if (!$targetUser) {
                errorResponse('Target user not found', 404);
            }
            if ($targetUser['role'] !== $targetRole) {
                errorResponse('Target user does not match selected role', 422);
            }
        }

        $message = isset($data['message']) ? (string) $data['message'] : '';
        $type = trim((string) ($data['type'] ?? 'system'));
        $targetRoute = isset($data['targetRoute']) ? (string) $data['targetRoute'] : null;
        $timeAgo = trim((string) ($data['timeAgo'] ?? 'Just now'));

        $notifId = adminInsertNotification(
            $pdo,
            $targetRole,
            $userId !== '' ? $userId : null,
            $title,
            $message,
            $type,
            $targetRoute,
            $timeAgo
        );

        successResponse([
            'id' => $notifId,
            'role' => $targetRole,
            'userId' => $userId !== '' ? $userId : null,
            'title' => $title,
            'sentBy' => $claims['sub'],
        ], 'Notification sent', 201);
    }

    if ($method === 'DELETE') {
        $notifId = adminRequireRecordId($data, 'Notification ID', ['notificationId']);
        $stmt = $pdo->prepare('DELETE FROM notifications WHERE id = ?');
        $stmt->execute([$notifId]);
        if ($stmt->rowCount() === 0) {
            errorResponse('Notification not found', 404);
        }
        successResponse(['id' => $notifId], 'Notification deleted');
    }

    errorResponse('Method not allowed for notifications', 405);
}
