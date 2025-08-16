List<DateTime> getDaysInMonth(DateTime date) {
  final firstDayOfMonth = DateTime(date.year, date.month, 1);
  final lastDayOfMonth = DateTime(date.year, date.month + 1, 0);

  List<DateTime> daysInMonth = [];
  for (int i = 0; i <= lastDayOfMonth.day - 1; i++) {
    daysInMonth.add(firstDayOfMonth.add(Duration(days: i)));
  }

  return daysInMonth;
}
