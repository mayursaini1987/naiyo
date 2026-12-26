import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';

/// In-memory shared queue that lets consumer booking requests reach the salon
/// owner's approval flow in offline/stub mode.
class BookingRequestStore {
  BookingRequestStore();

  final List<BookingRequest> _requests = <BookingRequest>[];

  List<BookingRequest> get requests => List<BookingRequest>.unmodifiable(
    _requests,
  );

  bool get isEmpty => _requests.isEmpty;

  void upsert(BookingRequest request) {
    final index = _indexOf(request.id);
    if (index == -1) {
      _requests.insert(0, request);
    } else {
      _requests[index] = request;
    }
  }

  BookingRequest? findByLookup(String lookup) {
    final index = _indexOf(lookup);
    if (index == -1) return null;
    return _requests[index];
  }

  BookingRequest? update(
    String lookup,
    BookingRequest Function(BookingRequest current) transform,
  ) {
    final index = _indexOf(lookup);
    if (index == -1) return null;
    final updated = transform(_requests[index]);
    _requests[index] = updated;
    return updated;
  }

  int _indexOf(String lookup) {
    final normalized = lookup.trim();
    if (normalized.isEmpty) return -1;
    final clean = normalized.startsWith('#')
        ? normalized.substring(1)
        : normalized;
    return _requests.indexWhere((request) {
      final code = request.bookingCode.trim();
      final codeWithoutHash = code.startsWith('#') ? code.substring(1) : code;
      return request.id == normalized ||
          code == normalized ||
          codeWithoutHash.toLowerCase() == clean.toLowerCase();
    });
  }
}
