/// Gregorian/Jalali conversion helpers used by the personnel calendar.
class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);
  final int year, month, day;

  static const monthNames = <String>[
    'فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور',
    'مهر','آبان','آذر','دی','بهمن','اسفند',
  ];
  static const weekDays = <String>['شنبه','یکشنبه','دوشنبه','سه‌شنبه','چهارشنبه','پنجشنبه','جمعه'];

  String get monthName => monthNames[month - 1];
  String get label => '$day $monthName $year';
  String get monthLabel => '$monthName $year';
  int get monthLength => month <= 6 ? 31 : (month <= 11 ? 30 : (isLeapYear(year) ? 30 : 29));

  static JalaliDate fromGregorian(DateTime date) {
    final gy = date.year, gm = date.month, gd = date.day;
    final gdm = <int>[0,31,((gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0) ? 29 : 28,31,30,31,30,31,31,30,31,30,31];
    var gy2 = gy - 1600;
    var gm2 = gm - 1;
    var gd2 = gd - 1;
    var gDayNo = 365 * gy2 + (gy2 + 3) ~/ 4 - (gy2 + 99) ~/ 100 + (gy2 + 399) ~/ 400;
    for (var i = 0; i < gm2; i++) { gDayNo += gdm[i + 1]; }
    gDayNo += gd2;
    var jDayNo = gDayNo - 79;
    final jNp = jDayNo ~/ 12053;
    jDayNo %= 12053;
    var jy = 979 + 33 * jNp + 4 * (jDayNo ~/ 1461);
    jDayNo %= 1461;
    if (jDayNo >= 366) {
      jy += (jDayNo - 1) ~/ 365;
      jDayNo = (jDayNo - 1) % 365;
    }
    final jm = jDayNo < 186 ? 1 + jDayNo ~/ 31 : 7 + (jDayNo - 186) ~/ 30;
    final jd = 1 + (jDayNo < 186 ? jDayNo % 31 : (jDayNo - 186) % 30);
    return JalaliDate(jy, jm, jd);
  }

  DateTime toGregorian() {
    var jy = year - 979;
    var jDayNo = 365 * jy + (jy ~/ 33) * 8 + ((jy % 33) + 3) ~/ 4;
    for (var i = 1; i < month; i++) { jDayNo += i <= 6 ? 31 : 30; }
    jDayNo += day - 1;
    var gDayNo = jDayNo + 79;
    var gy = 1600 + 400 * (gDayNo ~/ 146097);
    gDayNo %= 146097;
    var leap = true;
    if (gDayNo >= 36525) {
      gDayNo--;
      gy += 100 * (gDayNo ~/ 36524);
      gDayNo %= 36524;
      if (gDayNo >= 365) { gDayNo++; } else { leap = false; }
    }
    gy += 4 * (gDayNo ~/ 1461);
    gDayNo %= 1461;
    if (gDayNo >= 366) {
      leap = false;
      gDayNo--;
      gy += gDayNo ~/ 365;
      gDayNo %= 365;
    }
    final lengths = <int>[31, leap ? 29 : 28,31,30,31,30,31,31,30,31,30,31];
    var gm = 0;
    while (gm < 12 && gDayNo >= lengths[gm]) { gDayNo -= lengths[gm]; gm++; }
    return DateTime(gy, gm + 1, gDayNo + 1);
  }

  static bool isLeapYear(int year) {
    final start = JalaliDate(year, 1, 1).toGregorian();
    final next = JalaliDate(year + 1, 1, 1).toGregorian();
    return next.difference(start).inDays == 366;
  }

  JalaliDate addMonths(int delta) {
    final absolute = year * 12 + month - 1 + delta;
    final y = absolute ~/ 12;
    final m = absolute % 12 + 1;
    final maxDay = m <= 6 ? 31 : (m <= 11 ? 30 : (isLeapYear(y) ? 30 : 29));
    return JalaliDate(y, m, day > maxDay ? maxDay : day);
  }
}
