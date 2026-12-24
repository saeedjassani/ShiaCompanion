import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/pages/qibla_finder.dart';
import 'package:shia_companion/utils/bearing_certainty.dart';

void main() {
  double at(double distance, double accuracy) => bearingUncertaintyDegrees(
    distanceMetres: distance,
    accuracyMetres: accuracy,
  );

  test('a rough location is fine from afar and useless up close', () {
    expect(at(1200000, 25000), lessThan(2));
    expect(at(150, 5), closeTo(1.9, 0.1));
    expect(at(150, 100), greaterThan(maxBearingUncertaintyDegrees));
    expect(at(50, 100), 180);
    expect(at(0, 5), 180);
    expect(at(100, 0), 0);
  });

  test('a stored location is trusted less as it ages, up to a limit', () {
    expect(storedFixAccuracyMetres(Duration.zero), 500);
    expect(
      storedFixAccuracyMetres(const Duration(minutes: 6)),
      closeTo(10500, 1),
    );
    expect(storedFixAccuracyMetres(const Duration(days: 9)), 25000);
    expect(storedFixAccuracyMetres(null), 25000);
    // A clock that went backwards.
    expect(storedFixAccuracyMetres(const Duration(hours: -1)), 500);
  });

  test('a distance under a kilometre is in metres when it is exact', () {
    expect(formatDistanceKm(0.15, exact: true), '150 m');
    expect(formatDistanceKm(0.9999, exact: true), '999 m');
    expect(formatDistanceKm(0.15), 'Here');
    expect(formatDistanceKm(2.2, exact: true), '2 km');
  });
}
