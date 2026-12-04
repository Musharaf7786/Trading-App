/// Small date formatter so we don't need the `intl` package.
/// Example: `04 Dec 2026, 11:42:05 AM`.
String formatDateTime(DateTime dateTime) {
  const List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  final DateTime local = dateTime.toLocal();
  final int hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final String amPm = local.hour < 12 ? 'AM' : 'PM';

  String two(int value) => value.toString().padLeft(2, '0');

  return '${two(local.day)} ${months[local.month - 1]} ${local.year}, '
      '${two(hour12)}:${two(local.minute)}:${two(local.second)} $amPm';
}
