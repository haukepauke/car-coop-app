/// The server sends inclusive calendar dates without a time zone.
class CarBlackout {
  const CarBlackout({
    required this.startDate,
    required this.endDate,
    this.reason,
  });

  final DateTime startDate;
  final DateTime endDate;
  final String? reason;

  factory CarBlackout.fromJson(Map<String, dynamic> json) => CarBlackout(
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    reason: json['reason'] as String?,
  );

  bool contains(DateTime day) {
    // TableCalendar supplies UTC days even when the device uses local time.
    final date = DateTime(day.year, day.month, day.day);
    return !date.isBefore(startDate) && !date.isAfter(endDate);
  }
}
