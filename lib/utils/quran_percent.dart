/// How much of the Quran has been read, [percent] of 100, as the digits shown
/// for it: one decimal below 10, whole numbers from there.
///
/// Rounded down, so that 100 means all of it: the last thirty verses are
/// under half a percent, and rounding up said a Khatm was complete without
/// them.
String quranPercentDigits(double percent) {
  if (percent <= 0) return '0';
  return percent < 10
      ? ((percent * 10).floor() / 10).toStringAsFixed(1)
      : '${percent.floor()}';
}
