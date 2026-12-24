import 'dart:math';

/// How sure a direction is, given how surely we know where the reader stands.
///
/// From another country a location a few hundred metres out changes a bearing
/// by thousandths of a degree. Beside the Kaaba it changes it completely:
/// 100 metres of error at 150 metres away can turn the needle by 40°. So the
/// compass has to weigh the one against the other before it points.

/// Above this many degrees of possible error the compass does not point.
const double maxBearingUncertaintyDegrees = 15;

/// The most a bearing can be out by when the target is [distanceMetres] away
/// and the reader's position is only known to within [accuracyMetres].
/// 180 when they could be anywhere around the target.
double bearingUncertaintyDegrees({
  required double distanceMetres,
  required double accuracyMetres,
}) {
  if (accuracyMetres <= 0) return 0;
  if (accuracyMetres >= distanceMetres) return 180;
  return asin(accuracyMetres / distanceMetres) * 180 / pi;
}

/// How far out a city chosen by name can be: its one point in the city list
/// stands for the whole city.
const double chosenCityAccuracyMetres = 5000;

/// How far the reader may be from the location stored for prayer times, which
/// was a coarse fix to begin with and has not followed them since [age] ago.
/// A null [age] is a location of unknown age.
///
/// Grows at the speed of a car, up to a limit: past it, a stored location is
/// a sign that they live there rather than that they have left.
double storedFixAccuracyMetres(Duration? age) {
  const base = 500.0;
  const limit = 25000.0;
  if (age == null) return limit;
  final seconds = max(0, age.inSeconds);
  return min(limit, base + seconds * 100 / 3.6);
}
