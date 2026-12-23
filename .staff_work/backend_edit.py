from pathlib import Path
root = Path('.staff_work/backend')
def edit(rel, old, new):
    path = root / rel
    content = path.read_text(encoding='utf-8')
    assert content.count(old) == 1, (rel, old[:80], content.count(old))
    path.write_text(content.replace(old, new), encoding='utf-8')

edit('api/staff/helpers.php', '/**\n * Formats a staff database row', r'''/** Validate a staff image uploaded through the merchant KYC media endpoint. */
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
 * Formats a staff database row''')

edit('api/staff/index.php', '''        $isIdVerified = array_key_exists('isIdVerified', $data)
            ? (int) (bool) $data['isIdVerified']
            : (int) ($existing['is_id_verified'] ?? 0);
        $isSelfieVerified = array_key_exists('isSelfieVerified', $data)
            ? (int) (bool) $data['isSelfieVerified']
            : (int) ($existing['is_selfie_verified'] ?? 0);
''', '''        $photo = array_key_exists('photoUrl', $data)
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
''')
edit('api/staff/index.php', "is_selfie_verified=? WHERE id=? AND studio_id=?", "is_selfie_verified=?,photo_url=?,gov_id_type=?,gov_id_number=?,gov_id_doc_url=?,id_verification_note=?,selfie_verification_note=? WHERE id=? AND studio_id=?")
edit('api/staff/index.php', '''                $isSelfieVerified,
                $existingId,''', '''                $isSelfieVerified,
                $photo, $idType, $idNumber, $document, $idNote, $photoNote,
                $existingId,''')
edit('api/staff/index.php', '''    $id = uuid();
    $pdo->prepare('INSERT INTO staff (id,studio_id,name,role_designation,specialty,experience_years,rating,shift_label,is_on_floor,is_id_verified,is_selfie_verified) VALUES (?,?,?,?,?,?,?,?,?,?,?)')''', '''    $photo = staffMediaReference($data['photoUrl'] ?? null, (string) $claims['sub']);
    $document = staffMediaReference($data['govIdDocUrl'] ?? null, (string) $claims['sub']);
    $idType = truncateText(trim((string) ($data['govIdType'] ?? '')), 40) ?: null;
    $idNumber = truncateText(trim((string) ($data['govIdNumber'] ?? '')), 60) ?: null;
    $id = uuid();
    $pdo->prepare('INSERT INTO staff (id,studio_id,name,role_designation,specialty,experience_years,rating,shift_label,is_on_floor,is_id_verified,is_selfie_verified,photo_url,gov_id_type,gov_id_number,gov_id_doc_url) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)')''')
edit('api/staff/index.php', '''            (int) (bool) ($data['isIdVerified'] ?? 0),
            (int) (bool) ($data['isSelfieVerified'] ?? 0),''', '''            0,
            0,
            $photo, $idType, $idNumber, $document,''')
edit('api/registration/media.php', '''        if (!$found) {
            errorResponse('KYC document not found', 404);''', '''        if (!$found) {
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
            errorResponse('KYC document not found', 404);''')
edit('api/admin/handlers/operations.php', '''            $idVerified = (int) adminBoolParam($data, ['isIdVerified', 'is_id_verified'], (bool) $existing['is_id_verified']);
            $selfieVerified = (int) adminBoolParam($data, ['isSelfieVerified', 'is_selfie_verified'], (bool) $existing['is_selfie_verified']);
            $pdo->prepare('UPDATE staff SET is_id_verified = ?, is_selfie_verified = ? WHERE id = ?')
                ->execute([$idVerified, $selfieVerified, $staffId]);''', '''            $idVerified = (int) adminBoolParam($data, ['isIdVerified', 'is_id_verified'], (bool) $existing['is_id_verified']);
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
                ->execute([$idVerified, $selfieVerified, $idNote, $photoNote, $staffId]);''')
edit('api/admin/handlers/operations.php', '''        $isIdVerified = (int) adminBoolParam($data, ['isIdVerified', 'is_id_verified'], $isUpdate ? (bool) $existing['is_id_verified'] : false);
        $isSelfieVerified = (int) adminBoolParam($data, ['isSelfieVerified', 'is_selfie_verified'], $isUpdate ? (bool) $existing['is_selfie_verified'] : false);''', '''        $isIdVerified = $isUpdate ? (int) $existing['is_id_verified'] : 0;
        $isSelfieVerified = $isUpdate ? (int) $existing['is_selfie_verified'] : 0;''')
