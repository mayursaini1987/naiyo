/// Result of looking up an existing consumer by phone number for walk-in bookings.
final class WalkInClientLookup {
  const WalkInClientLookup({
    required this.found,
    this.id,
    this.name,
    required this.phoneNumber,
    this.clientType,
  });

  final bool found;
  final String? id;
  final String? name;
  final String phoneNumber;
  final String? clientType;

  factory WalkInClientLookup.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString().trim();
    final name = json['name']?.toString().trim();
    final rawFound = json['found'];
    final found = rawFound is bool
        ? rawFound
        : (id != null && id.isNotEmpty);
    return WalkInClientLookup(
      found: found,
      id: (id != null && id.isNotEmpty) ? id : null,
      name: (name != null && name.isNotEmpty) ? name : null,
      phoneNumber: (json['phoneNumber'] ?? json['phone_number'] ?? '')
          .toString()
          .trim(),
      clientType: (json['clientType'] ?? json['client_type'])?.toString().trim(),
    );
  }
}
