/// A calendar day on the phone's own clock, as a whole number of days
/// since 1 Jan 1970. Hint tokens refill and streaks count by local day
/// (design: "tokens refill only when local date > last refill date").
extension type const LocalDay(int index) implements Object {
  /// The local calendar day [time] falls on, whatever its time zone.
  factory LocalDay.of(DateTime time) {
    final local = time.toLocal();
    final midnight = DateTime.utc(local.year, local.month, local.day);
    return LocalDay(
      midnight.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
    );
  }

  bool isAfter(LocalDay other) => index > other.index;

  /// The day right after this one.
  LocalDay get next => LocalDay(index + 1);
}
