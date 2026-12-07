import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/time/local_day.dart';

void main() {
  test('counts local calendar days, whatever the hour', () {
    final morning = LocalDay.of(DateTime(2026, 12, 7, 0, 5));
    final night = LocalDay.of(DateTime(2026, 12, 7, 23, 55));
    expect(morning, night);
    expect(LocalDay.of(DateTime(2026, 12, 8, 0, 1)), morning.next);
    expect(LocalDay.of(DateTime(1970, 1, 2)).index, 1);
  });

  test('orders days', () {
    final d = LocalDay.of(DateTime(2026, 12, 7));
    expect(d.next.isAfter(d), isTrue);
    expect(d.isAfter(d), isFalse);
  });

  test('a month and a year boundary are one day apart', () {
    expect(
      LocalDay.of(DateTime(2027, 1, 1)),
      LocalDay.of(DateTime(2026, 12, 31)).next,
    );
  });
}
