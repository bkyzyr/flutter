const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatClock(int hour, int minute) {
  final h = hour.toString().padLeft(2, '0');
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatDay(DateTime date) {
  return '${date.day} ${_months[date.month - 1]}';
}

String formatTime(DateTime date) => formatClock(date.hour, date.minute);

String formatDate(DateTime date) {
  return '${formatDay(date)}, ${formatTime(date)}';
}

String formatDuration(Duration duration) {
  final days = duration.inDays;
  final hours = duration.inHours % 24;
  final minutes = duration.inMinutes % 60;
  return [
    if (days > 0) '${days}d',
    if (hours > 0) '${hours}h',
    '${minutes}m',
  ].join(' ');
}
