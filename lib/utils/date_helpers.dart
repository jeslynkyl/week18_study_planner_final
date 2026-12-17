import 'package:material_ui/material_ui.dart';

// Small date/time helpers. I wrote these by hand instead of adding the `intl` package so the app has as few dependencies as possible.
/// Strips the time part so two DateTimes on the same day compare as equal.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// True when both dates fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// DateTime.weekday (Monday = 1 ... Sunday = 7) -> weekday name.
String weekdayName(int weekday) => _weekdayNames[weekday - 1];

/// "Yesterday", "Today", "Tomorrow", or the weekday name for other days.
String relativeDayLabel(DateTime day) {
  final now = DateTime.now();
  // Compare in UTC so daylight-saving changes cannot make a day 23 or 25 hours long and throw off the day count.
  final diff = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return weekdayName(day.weekday);
}

/// Month number (1-12) -> month name.
String monthName(int month) => _months[month - 1];

/// Example: "December 15, 2026".
String formatDate(DateTime d) => '${monthName(d.month)} ${d.day}, ${d.year}';

/// Example: "1:00 PM". Converts 24-hour TimeOfDay to a 12-hour label.
String formatTime(TimeOfDay t) {
  final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final minute = t.minute.toString().padLeft(2, '0');
  final period = t.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}
