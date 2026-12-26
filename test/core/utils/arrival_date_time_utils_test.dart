import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';

void main() {
  group('arrival date/time validation', () {
    test('allows current minute and future timings', () {
      final now = DateTime(2026, 12, 26, 10, 30, 45);
      expect(
        isCurrentOrFutureArrival(DateTime(2026, 12, 26, 10, 30), now: now),
        isTrue,
      );
      expect(
        isCurrentOrFutureArrival(DateTime(2026, 12, 26, 10, 31), now: now),
        isTrue,
      );
      expect(
        isCurrentOrFutureArrival(DateTime(2026, 12, 27, 9, 0), now: now),
        isTrue,
      );
    });

    test('rejects past date and past time on current date', () {
      final now = DateTime(2026, 12, 26, 10, 30);
      expect(
        isCurrentOrFutureArrival(DateTime(2026, 12, 26, 10, 29), now: now),
        isFalse,
      );
      expect(
        isCurrentOrFutureArrival(DateTime(2026, 12, 25, 23, 59), now: now),
        isFalse,
      );
    });

    test('nextArrivalSlot rounds up to the next 15 minute slot', () {
      expect(
        nextArrivalSlot(DateTime(2026, 12, 26, 10, 31)),
        DateTime(2026, 12, 26, 10, 45),
      );
      expect(
        nextArrivalSlot(DateTime(2026, 12, 26, 23, 50)),
        DateTime(2026, 12, 27, 0, 0),
      );
    });
  });
}
