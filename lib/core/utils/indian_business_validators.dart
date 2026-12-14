/// Validation helpers and reference lists for Indian salon businesses,
/// tax registrations, municipal licenses, banking, and owner KYC.
abstract final class IndianBusinessValidators {
  static const List<String> salonCategories = [
    'Unisex Studio',
    "Men's Salon",
    "Women's Parlour",
    'Spa & Wellness',
  ];

  static const List<String> indianStates = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chandigarh',
    'Chhattisgarh',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu & Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Puducherry',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> amenityOptions = [
    'AC',
    'UPI/Card',
    'Parking',
    'Wi-Fi',
    'Wheelchair Access',
  ];

  static const Map<String, String> entityTypeLabels = {
    'sole_proprietorship': 'Sole Proprietorship',
    'partnership': 'Partnership Firm',
    'llp': 'LLP (Limited Liability Partnership)',
    'private_limited': 'Private Limited (Pvt Ltd)',
    'opc': 'One Person Company (OPC)',
  };

  static const Map<String, String> kycIdTypeLabels = {
    'aadhaar_masked': 'Aadhaar (Masked Last 4)',
    'passport': 'Passport',
    'driving_licence': 'Driving Licence',
    'voter_id': 'Voter ID',
  };

  static final RegExp _pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');
  static final RegExp _panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp _gstRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );
  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
  static final RegExp _udyamRegex = RegExp(
    r'^UDYAM-[A-Z]{2}-[0-9]{2}-[0-9]{7}$',
    caseSensitive: false,
  );
  static final RegExp _upiRegex = RegExp(r'^[a-zA-Z0-9._-]{2,}@[a-zA-Z]{2,}$');

  static String? validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? validateIndianPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Salon contact phone is required';
    }
    var digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(digits)) {
      return 'Enter a valid 10-digit Indian mobile number';
    }
    return null;
  }

  static String? validatePincode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '6-digit PIN code is required';
    }
    if (!_pincodeRegex.hasMatch(trimmed)) {
      return 'Enter a valid 6-digit Indian PIN code';
    }
    return null;
  }

  static String? validateOpeningDate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Salon opening date is required';
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) {
      return 'Select a valid date (YYYY-MM-DD)';
    }
    final maxAllowed = DateTime.now().add(const Duration(days: 90));
    if (parsed.isAfter(maxAllowed)) {
      return 'Opening date cannot be more than 90 days ahead';
    }
    return null;
  }

  static String? validatePan(String? value) {
    final normalized = value?.trim().toUpperCase() ?? '';
    if (normalized.isEmpty) {
      return 'PAN number is required';
    }
    if (!_panRegex.hasMatch(normalized)) {
      return 'Enter a valid 10-character PAN (e.g. AAACN4920R)';
    }
    return null;
  }

  static String? validateGst(String? value, {required bool isGstRegistered}) {
    if (!isGstRegistered) return null;
    final normalized = value?.trim().toUpperCase() ?? '';
    if (normalized.isEmpty) {
      return 'GSTIN is required when GST registered';
    }
    if (!_gstRegex.hasMatch(normalized)) {
      return 'Enter a valid 15-character Indian GSTIN';
    }
    return null;
  }

  static String? validateUdyam(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_udyamRegex.hasMatch(trimmed)) {
      return 'Format: UDYAM-XX-00-0000000';
    }
    return null;
  }

  static String? validateIfsc(String? value) {
    final normalized = value?.trim().toUpperCase() ?? '';
    if (normalized.isEmpty) {
      return 'IFSC code is required';
    }
    if (!_ifscRegex.hasMatch(normalized)) {
      return 'Enter a valid 11-character IFSC (e.g. HDFC0001234)';
    }
    return null;
  }

  static String? validateBankAccount(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Bank account number is required';
    }
    if (digits.length < 9 || digits.length > 18) {
      return 'Account number must be 9 to 18 digits';
    }
    return null;
  }

  static String? validateConfirmBankAccount(String? value, String primary) {
    final confirmDigits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    final primaryDigits = primary.replaceAll(RegExp(r'\D'), '');
    if (confirmDigits.isEmpty) {
      return 'Please re-enter bank account number';
    }
    if (confirmDigits != primaryDigits) {
      return 'Bank account numbers do not match';
    }
    return null;
  }

  static String? validateUpiId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_upiRegex.hasMatch(trimmed)) {
      return 'Enter a valid UPI ID (e.g. studio@okhdfcbank)';
    }
    return null;
  }

  static String? validateKycIdNumber(String? value, String idType) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Identity document number is required';
    }
    if (idType == 'aadhaar_masked') {
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digits.length != 12 && digits.length != 4) {
        return 'Enter 12-digit Aadhaar or last 4 digits';
      }
    }
    return null;
  }

  /// Masks Aadhaar input to `XXXX-XXXX-1234` so full 12-digit numbers are not stored raw.
  static String maskKycId(String idType, String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) return '';
    if (idType == 'aadhaar_masked') {
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      final last4 = digits.length >= 4
          ? digits.substring(digits.length - 4)
          : digits;
      return last4.isEmpty ? '' : 'XXXX-XXXX-$last4';
    }
    if (trimmed.length <= 4) return trimmed;
    return '${'X' * (trimmed.length - 4)}${trimmed.substring(trimmed.length - 4)}';
  }
}
