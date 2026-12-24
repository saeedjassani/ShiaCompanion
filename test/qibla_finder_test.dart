import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/data/holy_sites.dart';
import 'package:shia_companion/models/compass_reading.dart';
import 'package:shia_companion/pages/qibla_finder.dart';
import 'package:shia_companion/services/compass_service.dart';
import 'package:shia_companion/services/location_service.dart';
import 'package:shia_companion/services/precise_position_source.dart';
import 'package:shia_companion/utils/geo_utils.dart';
import 'package:shia_companion/utils/geomagnetism.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/qibla_compass_dial.dart';

/// A compass whose readings the test writes by hand.
class _FakeCompass implements CompassSource {
  _FakeCompass({this.available = true, this.requiresPermission = false});

  final bool available;
  final StreamController<CompassReading> _controller =
      StreamController<CompassReading>.broadcast();

  @override
  final bool requiresPermission;

  bool permissionGranted = true;
  int permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Stream<CompassReading>? open() => available ? _controller.stream : null;

  void emit(double heading, {NorthReference? reference, double? accuracy}) {
    _controller.add(
      CompassReading(
        headingDegrees: heading,
        reference: reference ?? NorthReference.magnetic,
        accuracyDegrees: accuracy,
      ),
    );
  }

  Future<void> close() => _controller.close();
}

/// A GPS the test walks around by hand.
class _FakePositions implements PrecisePositionSource {
  _FakePositions({this.allowed = true});

  bool allowed;
  int requests = 0;
  final StreamController<PositionFix> _controller =
      StreamController<PositionFix>.broadcast();

  bool get isFollowed => _controller.hasListener;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> request() async {
    requests++;
    return allowed = true;
  }

  @override
  Stream<PositionFix> open() => _controller.stream;

  void emit(GeoPoint point, {double accuracy = 5, Duration? age}) {
    _controller.add(
      PositionFix(
        point: point,
        accuracyMetres: accuracy,
        measuredAt: DateTime.now().subtract(age ?? Duration.zero),
      ),
    );
  }

  Future<void> close() => _controller.close();
}

/// A point [north] and [east] metres from the Kaaba.
GeoPoint _nearKaaba({double north = 0, double east = 0}) => GeoPoint(
  kaabaLatitude + north / 111195,
  kaabaLongitude + east / (111195 * math.cos(kaabaLatitude * math.pi / 180)),
);

/// Berkeley, California — far enough west that the declination correction is
/// worth about 13°, and far enough from Makkah that the great-circle bearing
/// is north-east rather than the south-east a flat map suggests.
const GeoPoint _berkeley = GeoPoint(37.87, -122.27);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    LocationService.instance.resetForTest();
    lat = _berkeley.latitude;
    long = _berkeley.longitude;
    city = 'Berkeley';
    // Fresh enough that the page does not try to fetch a real position.
    LocationService.instance.setUpdatedAtForTest(DateTime.now());
  });

  tearDown(() {
    lat = null;
    long = null;
    city = null;
  });

  Future<_FakeCompass> pumpPage(
    WidgetTester tester, {
    bool available = true,
    bool requiresPermission = false,
    _FakePositions? positions,
  }) async {
    final compass = _FakeCompass(
      available: available,
      requiresPermission: requiresPermission,
    );
    addTearDown(compass.close);
    await tester.pumpWidget(
      MaterialApp(
        home: QiblaFinder(
          compassSource: compass,
          positionSource: positions ?? _FakePositions(allowed: false),
        ),
      ),
    );
    await tester.pump();
    return compass;
  }

  /// Feeds one heading in repeatedly so the display's low-pass filter settles
  /// on it, the way holding the phone still would.
  Future<void> settleOn(
    WidgetTester tester,
    _FakeCompass compass,
    double heading, {
    NorthReference? reference,
  }) async {
    for (var i = 0; i < 60; i++) {
      compass.emit(heading, reference: reference);
      await tester.pump();
    }
  }

  testWidgets('starts on the Kaaba and reports the great-circle direction', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Kaaba, Makkah'), findsOneWidget);

    // Roughly 19° east of north from the Bay Area. The exact value is
    // whatever the shared bearing maths says; what is asserted here is that
    // the screen shows that value rather than inventing its own.
    final expected = qiblaBearingDegrees(_berkeley);
    expect(expected, closeTo(19, 2));
    expect(find.text(formatBearing(expected)), findsOneWidget);
  });

  testWidgets('corrects a magnetic reading for local declination', (
    tester,
  ) async {
    final compass = await pumpPage(tester);

    // The device says it is pointing at magnetic north. True north is about
    // 13° to the west of that here, so the screen should say the user is
    // facing roughly 13°, not 0°.
    await settleOn(tester, compass, 0);

    final declination = magneticDeclinationDegrees(_berkeley);
    expect(declination, closeTo(13, 2));

    // The first reading is adopted verbatim — the low-pass filter only damps
    // what comes after — so the displayed heading is exactly the corrected one.
    expect(find.text(formatBearing(declination)), findsOneWidget);
    expect(find.text(formatBearing(0)), findsNothing);
  });

  testWidgets('a true-north reading is used as-is', (tester) async {
    final compass = await pumpPage(tester);

    // iOS hands back a heading Core Location has already corrected. Adding the
    // declination again would double-count it, so pointing at true north must
    // read as north.
    await settleOn(tester, compass, 0, reference: NorthReference.geographic);

    expect(find.textContaining('N · 0°'), findsOneWidget);
  });

  testWidgets('says which way to turn, and confirms when you are facing it', (
    tester,
  ) async {
    final compass = await pumpPage(tester);
    final qibla = qiblaBearingDegrees(_berkeley);
    final declination = magneticDeclinationDegrees(_berkeley);

    // Pointing due south: the Kaaba is a long way round to the left.
    await settleOn(tester, compass, 180 - declination);
    expect(find.textContaining('Turn left'), findsOneWidget);

    // Now pointing at it.
    await settleOn(tester, compass, qibla - declination);
    expect(find.text('Facing Kaaba'), findsOneWidget);
  });

  testWidgets('switches to another shrine and remembers the choice', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    final karbala = otherHolySites.firstWhere(
      (site) => site.id == 'imam_husayn_karbala',
    );
    await tester.tap(find.text(karbala.name));
    await tester.pumpAndSettle();

    expect(find.text('${karbala.name}, ${karbala.city}'), findsOneWidget);
    expect(
      find.text(
        formatBearing(initialBearingDegrees(_berkeley, karbala.location)),
      ),
      findsOneWidget,
    );
    expect(SP.prefs.getString('qibla_target_site'), karbala.id);
  });

  testWidgets('falls back to a north-up dial when there is no compass', (
    tester,
  ) async {
    await pumpPage(tester, available: false);
    await tester.pump();

    expect(find.text('No compass on this device'), findsOneWidget);
    // Still useful: the bearing from true north is on screen even with no
    // sensor to orient it against.
    expect(find.textContaining('of true north'), findsOneWidget);
  });

  testWidgets('reports no compass when readings never arrive', (tester) async {
    await pumpPage(tester);

    expect(find.text('No compass on this device'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('No compass on this device'), findsOneWidget);
  });

  testWidgets('asks for browser permission before listening', (tester) async {
    final compass = await pumpPage(tester, requiresPermission: true);

    expect(find.text('Turn on the compass'), findsOneWidget);
    // Above the dial, so on screen without scrolling.
    await tester.tap(find.text('Allow compass'));
    await tester.pumpAndSettle();

    expect(compass.permissionRequests, 1);
    expect(find.text('Turn on the compass'), findsNothing);
  });

  testWidgets('prompts for calibration once readings stay coarse', (
    tester,
  ) async {
    final compass = await pumpPage(tester);
    const card = 'Compass needs calibrating';

    compass.emit(30, accuracy: 5);
    await tester.pump();
    expect(find.text(card), findsNothing);

    // Android's "medium" (30°) is where most phones sit: never a warning.
    compass.emit(30, accuracy: 30);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text(card), findsNothing);

    // A brief coarse spike, as from a tilt, passes without one too.
    compass.emit(30, accuracy: 45);
    await tester.pump(const Duration(seconds: 1));
    compass.emit(30, accuracy: 15);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text(card), findsNothing);

    // Coarse for a few seconds: now it asks.
    compass.emit(30, accuracy: 45);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text(card), findsOneWidget);
    expect(find.textContaining('45°'), findsOneWidget);

    // A good reading that lasts takes it away...
    compass.emit(30, accuracy: 10);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(card), findsNothing);

    // ...and having just calibrated, a short relapse does not bring it back.
    compass.emit(30, accuracy: 45);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text(card), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(card), findsOneWidget);
  });

  testWidgets('the calibration card does not move the dial', (tester) async {
    final compass = await pumpPage(tester);
    compass.emit(30, accuracy: 10);
    await tester.pump();
    final before = tester.getTopLeft(find.byType(QiblaCompassDial));

    compass.emit(30, accuracy: 45);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Compass needs calibrating'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(QiblaCompassDial)), before);
  });

  testWidgets('asks for a location when there is none', (tester) async {
    lat = null;
    long = null;
    city = null;

    await pumpPage(tester);

    expect(find.text('Location needed'), findsOneWidget);
    expect(find.text('Waiting for your location'), findsOneWidget);
    // Sharing the location is not the only way out: a city works too, even
    // while a fetch is running.
    expect(find.text('Choose city'), findsOneWidget);
  });

  group('beside the Kaaba', () {
    double? needle(WidgetTester tester) => tester
        .widget<QiblaCompassDial>(find.byType(QiblaCompassDial))
        .targetBearingDegrees;

    /// What prayer times keep for someone who chose Makkah by name: the one
    /// point of the city list, 900 m from the Kaaba.
    void chooseMakkah() {
      SP.prefs.setBool(LocationService.manualKey, true);
      LocationService.instance.restore();
      lat = 21.43;
      long = 39.83;
      city = 'Makkah';
    }

    Future<_FakePositions> open(
      WidgetTester tester, {
      bool allowed = true,
    }) async {
      final positions = _FakePositions(allowed: allowed);
      addTearDown(positions.close);
      final compass = await pumpPage(tester, positions: positions);
      compass.emit(0, reference: NorthReference.geographic);
      await tester.pump();
      return positions;
    }

    testWidgets('follows the reader all the way round it', (tester) async {
      chooseMakkah();
      final positions = await open(tester);

      for (final (north, east, bearing) in [
        (150.0, 0.0, 180.0),
        (0.0, 150.0, 270.0),
        (-150.0, 0.0, 0.0),
        (0.0, -150.0, 90.0),
        (106.0, 106.0, 225.0),
      ]) {
        positions.emit(_nearKaaba(north: north, east: east));
        await tester.pump();
        await tester.pump();
        expect(
          relativeBearingDegrees(needle(tester)!, bearing).abs(),
          lessThan(1),
        );
        expect(find.text('150 m'), findsOneWidget);
      }
      // Prayer times keep the city they were given.
      expect(lat, 21.43);
    });

    testWidgets('does not point from the middle of the city', (tester) async {
      chooseMakkah();
      final positions = await open(tester, allowed: false);

      expect(needle(tester), isNull);
      expect(find.textContaining('Facing'), findsNothing);
      expect(find.text('Exact location needed'), findsOneWidget);

      await tester.tap(find.text('Use my location'));
      await tester.pumpAndSettle();
      expect(positions.requests, 1);
      positions.emit(_nearKaaba(north: 150));
      await tester.pumpAndSettle();
      expect(needle(tester), closeTo(180, 1));
      expect(find.text('Exact location needed'), findsNothing);
    });

    testWidgets('says so when the fix is too rough to point from', (
      tester,
    ) async {
      chooseMakkah();
      final positions = await open(tester);
      expect(find.text('Finding your exact location'), findsOneWidget);

      positions.emit(_nearKaaba(north: 150), accuracy: 100);
      await tester.pumpAndSettle();
      expect(needle(tester), isNull);
      expect(find.textContaining('to within 100 m'), findsOneWidget);
      expect(find.text('150 m'), findsNothing);

      positions.emit(_nearKaaba(north: 150), accuracy: 8);
      await tester.pumpAndSettle();
      expect(needle(tester), closeTo(180, 1));
      expect(find.text('Exact location needed'), findsNothing);
    });

    testWidgets('explains itself when no fix arrives', (tester) async {
      chooseMakkah();
      await open(tester);
      expect(find.text('Exact location needed'), findsNothing);
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('Exact location needed'), findsOneWidget);
    });

    testWidgets('does not trust the position the phone remembered', (
      tester,
    ) async {
      final positions = await open(tester);
      // Remembered from the hotel, and claiming to be good.
      positions.emit(_nearKaaba(east: 800), age: const Duration(minutes: 20));
      await tester.pump();
      await tester.pump();
      expect(find.text('800 m'), findsNothing);

      positions.emit(_nearKaaba(north: 150));
      await tester.pump();
      await tester.pump();
      expect(needle(tester), closeTo(180, 1));
      await tester.pump(const Duration(seconds: 6));
      expect(needle(tester), closeTo(180, 1));
    });

    testWidgets('still points on a phone whose clock is wrong', (tester) async {
      chooseMakkah();
      final positions = await open(tester);
      positions.emit(_nearKaaba(north: 150), age: const Duration(hours: 3));
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(needle(tester), closeTo(180, 1));
    });

    testWidgets('a Wi-Fi fix does not swing a GPS one about', (tester) async {
      final positions = await open(tester);
      positions.emit(_nearKaaba(north: 300));
      await tester.pump();
      positions.emit(_nearKaaba(east: 300), accuracy: 40);
      await tester.pump();
      await tester.pump();
      expect(needle(tester), closeTo(180, 1));
    });

    testWidgets('stops following in the background', (tester) async {
      final positions = await open(tester);
      expect(positions.isFollowed, isTrue);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(positions.isFollowed, isFalse);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(positions.isFollowed, isTrue);
    });
  });
}
