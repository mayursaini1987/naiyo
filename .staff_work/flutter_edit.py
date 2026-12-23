from pathlib import Path
def edit(rel, old, new):
    p=Path(rel)
    s=p.read_text(encoding='utf-8')
    assert s.count(old)==1,(rel,old[:80],s.count(old))
    p.write_text(s.replace(old,new),encoding='utf-8')
base='lib/features/salon_merchant/staff_services/'
model=base+'data/models/merchant_staff_member.dart'
edit(model,'''    required this.isSelfieVerified,
''','''    required this.isSelfieVerified,
    this.photoUrl = '',
    this.govIdType = '',
    this.govIdNumber = '',
    this.govIdDocUrl = '',
    this.idVerificationNote = '',
    this.selfieVerificationNote = '',
''')
edit(model,'''  final bool isSelfieVerified;
''','''  final bool isSelfieVerified;
  final String photoUrl;
  final String govIdType;
  final String govIdNumber;
  final String govIdDocUrl;
  final String idVerificationNote;
  final String selfieVerificationNote;
''')
edit(model,'''      isSelfieVerified: parseJsonBool(
        json['isSelfieVerified'] ?? json['is_selfie_verified'],
      ),''','''      isSelfieVerified: parseJsonBool(
        json['isSelfieVerified'] ?? json['is_selfie_verified'],
      ),
      photoUrl: parseJsonString(json['photoUrl']),
      govIdType: parseJsonString(json['govIdType']),
      govIdNumber: parseJsonString(json['govIdNumber']),
      govIdDocUrl: parseJsonString(json['govIdDocUrl']),
      idVerificationNote: parseJsonString(json['idVerificationNote']),
      selfieVerificationNote: parseJsonString(json['selfieVerificationNote']),''')
edit(model,'''    bool? isSelfieVerified,
''','''    bool? isSelfieVerified,
    String? photoUrl,
    String? govIdType,
    String? govIdNumber,
    String? govIdDocUrl,
''')
edit(model,'''      isSelfieVerified: isSelfieVerified ?? this.isSelfieVerified,
''','''      isSelfieVerified: isSelfieVerified ?? this.isSelfieVerified,
      photoUrl: photoUrl ?? this.photoUrl,
      govIdType: govIdType ?? this.govIdType,
      govIdNumber: govIdNumber ?? this.govIdNumber,
      govIdDocUrl: govIdDocUrl ?? this.govIdDocUrl,
      idVerificationNote: govIdType != null || govIdNumber != null || govIdDocUrl != null ? '' : idVerificationNote,
      selfieVerificationNote: photoUrl != null ? '' : selfieVerificationNote,
''')
params='''    required bool isSelfieVerified,
'''
more='''    required bool isSelfieVerified,
    String? govIdType,
    String? govIdNumber,
    PickedStudioMedia? photo,
    PickedStudioMedia? govIdDocument,
'''
for rel in [base+'data/repository/merchant_staff_services_repository.dart',base+'data/repository/merchant_staff_services_repository_impl.dart',base+'presentation/controllers/merchant_staff_services_controller.dart']:
    edit(rel,params,more)
    p=Path(rel); s=p.read_text(); p.write_text("import 'package:naiyo/core/services/studio_media_picker_service.dart';\n"+s)
controller=base+'presentation/controllers/merchant_staff_services_controller.dart'
edit(controller,'''      isSelfieVerified: isSelfieVerified,
''','''      isSelfieVerified: isSelfieVerified,
      govIdType: govIdType,
      govIdNumber: govIdNumber,
      photo: photo,
      govIdDocument: govIdDocument,
''')
impl=base+'data/repository/merchant_staff_services_repository_impl.dart'
edit(impl,'''    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staff,''','''    String? photoUrl;
    String? documentUrl;
    if (photo != null) {
      final upload = await uploadOrEncodeStudioMedia(media: photo, mediaRole: 'kyc_doc', apiClient: _api);
      if (upload is ResultError<String>) return ResultError(upload.failure);
      photoUrl = (upload as Success<String>).data;
    }
    if (govIdDocument != null) {
      final upload = await uploadOrEncodeStudioMedia(media: govIdDocument, mediaRole: 'kyc_doc', apiClient: _api);
      if (upload is ResultError<String>) return ResultError(upload.failure);
      documentUrl = (upload as Success<String>).data;
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.staff,''')
edit(impl,'''          'isSelfieVerified': isSelfieVerified,
''','''          'isSelfieVerified': isSelfieVerified,
          if (govIdType != null) 'govIdType': govIdType.trim(),
          if (govIdNumber != null) 'govIdNumber': govIdNumber.trim(),
          if (photoUrl != null) 'photoUrl': photoUrl,
          if (documentUrl != null) 'govIdDocUrl': documentUrl,
''')
edit(impl,'''            isSelfieVerified: isSelfieVerified,
          );''','''            isSelfieVerified: photoUrl != null ? false : isSelfieVerified,
            isIdVerified: documentUrl != null || govIdType != null || govIdNumber != null ? false : isIdVerified,
            photoUrl: photoUrl,
            govIdDocUrl: documentUrl,
            govIdType: govIdType,
            govIdNumber: govIdNumber,
          );'''.replace('            isSelfieVerified:', '            isSelfieVerified:')) if False else None
edit(impl,'''            isIdVerified: isIdVerified,
            isSelfieVerified: isSelfieVerified,
          );''','''            isIdVerified: documentUrl != null || govIdType != null || govIdNumber != null ? false : isIdVerified,
            isSelfieVerified: photoUrl != null ? false : isSelfieVerified,
            photoUrl: photoUrl,
            govIdDocUrl: documentUrl,
            govIdType: govIdType,
            govIdNumber: govIdNumber,
          );''')
edit(impl,'''        isSelfieVerified: isSelfieVerified,
      );
      _staff.add(member);''','''        isSelfieVerified: isSelfieVerified,
        photoUrl: photoUrl ?? '',
        govIdDocUrl: documentUrl ?? '',
        govIdType: govIdType ?? '',
        govIdNumber: govIdNumber ?? '',
      );
      _staff.add(member);''')
