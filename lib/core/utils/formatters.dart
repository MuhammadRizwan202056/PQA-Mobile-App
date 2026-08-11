String format12Hour(int hour) {
  final normalizedHour = hour % 24;
  final isPm = normalizedHour >= 12;
  final displayHour = normalizedHour == 0
      ? 12
      : (normalizedHour > 12 ? normalizedHour - 12 : normalizedHour);

  return '$displayHour:00 ${isPm ? 'PM' : 'AM'}';
}

String formatReadable(DateTime dateTime) {
  const weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final weekday = weekdays[dateTime.weekday - 1];
  final day = dateTime.day.toString().padLeft(2, '0');
  final month = dateTime.month.toString().padLeft(2, '0');
  final year = dateTime.year.toString();
  final hour = dateTime.hour == 0
      ? 12
      : (dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour);
  final minute = dateTime.minute.toString().padLeft(2, '0');
  final suffix = dateTime.hour >= 12 ? 'PM' : 'AM';

  return '$weekday, $day/$month/$year • $hour:$minute $suffix';
}
