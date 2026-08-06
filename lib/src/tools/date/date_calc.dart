// Pure date arithmetic helpers.

class DateDiff {
  DateDiff(this.years, this.months, this.days, this.totalDays);
  final int years;
  final int months;
  final int days;
  final int totalDays;
}

/// Calendar difference between two dates, broken into years/months/days plus a
/// total number of days. Order-independent.
DateDiff dateDifference(DateTime a, DateTime b) {
  var start = DateUtilsX.dateOnly(a);
  var end = DateUtilsX.dateOnly(b);
  if (end.isBefore(start)) {
    final t = start;
    start = end;
    end = t;
  }
  var years = end.year - start.year;
  var months = end.month - start.month;
  var days = end.day - start.day;
  if (days < 0) {
    months -= 1;
    final prevMonth = DateTime(end.year, end.month, 0); // day 0 -> last day prev
    days += prevMonth.day;
  }
  if (months < 0) {
    years -= 1;
    months += 12;
  }
  final totalDays = end.difference(start).inDays;
  return DateDiff(years, months, days, totalDays);
}

/// Adds/subtracts a number of days/weeks/months/years to a date.
DateTime addToDate(
  DateTime date, {
  int years = 0,
  int months = 0,
  int weeks = 0,
  int days = 0,
}) {
  final base = DateTime(date.year + years, date.month + months, date.day);
  return base.add(Duration(days: days + weeks * 7));
}

class DateUtilsX {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
