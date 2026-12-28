// current month number from the start date (1 to total)
int currentMonth(DateTime start, int total) {
  final now = DateTime.now();
  var m = (now.year - start.year) * 12 + now.month - start.month + 1;
  if (m < 1) m = 1;
  if (m > total) m = total;
  return m;
}

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

// readable label for a committee month, example: "Mar 2027"
String monthLabel(DateTime start, int month) {
  final d = DateTime(start.year, start.month + month - 1);
  return '${_monthNames[d.month - 1]} ${d.year}';
}
