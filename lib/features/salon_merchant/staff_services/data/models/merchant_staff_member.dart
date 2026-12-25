import 'package:naiyo/core/network/json_parsers.dart';

/// Domain entity representing a barber or stylist on a salon merchant's roster.
class MerchantStaffMember {
  const MerchantStaffMember({
    required this.id,
    required this.name,
    this.roleDesignationId,
    this.roleDesignation = '',
    required this.specialty,
    this.specialtyCategoryIds = const <String>[],
    required this.experienceYears,
    required this.rating,
    required this.shiftLabel,
    required this.isOnFloor,
    required this.isIdVerified,
    required this.isSelfieVerified,
    this.photoUrl = '',
    this.govIdType = '',
    this.govIdNumber = '',
    this.govIdDocUrl = '',
    this.idVerificationNote = '',
    this.selfieVerificationNote = '',
  });

  final String id;
  final String name;
  final String? roleDesignationId;
  final String roleDesignation;
  final String specialty;
  final List<String> specialtyCategoryIds;
  final int experienceYears;
  final double rating;
  final String shiftLabel;
  final bool isOnFloor;
  final bool isIdVerified;
  final bool isSelfieVerified;
  final String photoUrl;
  final String govIdType;
  final String govIdNumber;
  final String govIdDocUrl;
  final String idVerificationNote;
  final String selfieVerificationNote;

  bool get isFullyVerified => isIdVerified && isSelfieVerified;

  factory MerchantStaffMember.fromJson(Map<String, dynamic> json) {
    return MerchantStaffMember(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      roleDesignationId: parseJsonFirstNonEmptyString([
        json['roleDesignationId'],
        json['role_designation_id'],
      ]),
      roleDesignation:
          parseJsonFirstNonEmptyString([
            json['roleDesignation'],
            json['role_designation'],
            json['designation'],
          ]) ??
          '',
      specialty: parseJsonString(json['specialty']),
      specialtyCategoryIds: json['specialtyCategoryIds'] is List
          ? (json['specialtyCategoryIds'] as List)
                .map((value) => value.toString())
                .toList(growable: false)
          : const <String>[],
      experienceYears: parseJsonInt(
        json['experienceYears'] ?? json['experience_years'],
      ),
      rating: parseJsonDouble(json['rating'], 4.8),
      shiftLabel: parseJsonString(
        json['shiftLabel'] ?? json['shift_label'],
        '10:00 AM – 7:00 PM',
      ),
      isOnFloor: parseJsonBool(json['isOnFloor'] ?? json['is_on_floor']),
      isIdVerified: parseJsonBool(
        json['isIdVerified'] ?? json['is_id_verified'],
      ),
      isSelfieVerified: parseJsonBool(
        json['isSelfieVerified'] ?? json['is_selfie_verified'],
      ),
      photoUrl: parseJsonString(json['photoUrl']),
      govIdType: parseJsonString(json['govIdType']),
      govIdNumber: parseJsonString(json['govIdNumber']),
      govIdDocUrl: parseJsonString(json['govIdDocUrl']),
      idVerificationNote: parseJsonString(json['idVerificationNote']),
      selfieVerificationNote: parseJsonString(json['selfieVerificationNote']),
    );
  }

  MerchantStaffMember copyWith({
    String? name,
    String? roleDesignationId,
    String? roleDesignation,
    String? specialty,
    List<String>? specialtyCategoryIds,
    int? experienceYears,
    double? rating,
    String? shiftLabel,
    bool? isOnFloor,
    bool? isIdVerified,
    bool? isSelfieVerified,
    String? photoUrl,
    String? govIdType,
    String? govIdNumber,
    String? govIdDocUrl,
  }) {
    return MerchantStaffMember(
      id: id,
      name: name ?? this.name,
      roleDesignationId: roleDesignationId ?? this.roleDesignationId,
      roleDesignation: roleDesignation ?? this.roleDesignation,
      specialty: specialty ?? this.specialty,
      specialtyCategoryIds: specialtyCategoryIds ?? this.specialtyCategoryIds,
      experienceYears: experienceYears ?? this.experienceYears,
      rating: rating ?? this.rating,
      shiftLabel: shiftLabel ?? this.shiftLabel,
      isOnFloor: isOnFloor ?? this.isOnFloor,
      isIdVerified: isIdVerified ?? this.isIdVerified,
      isSelfieVerified: isSelfieVerified ?? this.isSelfieVerified,
      photoUrl: photoUrl ?? this.photoUrl,
      govIdType: govIdType ?? this.govIdType,
      govIdNumber: govIdNumber ?? this.govIdNumber,
      govIdDocUrl: govIdDocUrl ?? this.govIdDocUrl,
      idVerificationNote:
          govIdType != null || govIdNumber != null || govIdDocUrl != null
          ? ''
          : idVerificationNote,
      selfieVerificationNote: photoUrl != null ? '' : selfieVerificationNote,
    );
  }
}
