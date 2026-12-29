import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/home/home_header.dart';
import 'package:shia_companion/services/azaan_opt_in_service.dart';
import 'package:shia_companion/services/first_run_setup.dart';
import 'package:shia_companion/services/location_service.dart';
import 'package:shia_companion/utils/permission_explainers.dart';
import 'package:shia_companion/utils/prayer_calculation_method.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/widget_prayer_time_selection.dart';
import 'package:shia_companion/utils/timezone_database.dart';
import 'package:shia_companion/widgets/outline_icon.dart';
import 'package:shia_companion/widgets/prayer_times_widget.dart';
import 'package:timezone/timezone.dart' as tz;
import 'helpers/finders.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ensureTimeZoneDatabaseInitialized();

  final service = LocationService.instance;

  /// 16 June 2024 on Najaf's clock, where these tests are set: on the
  /// machine's, which prayer comes next would depend on its time zone.
  DateTime najafTime([int hour = 0]) =>
      tz.TZDateTime(tz.getLocation('Asia/Baghdad'), 2024, 6, 16, hour);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    lat = null;
    long = null;
    city = null;
    lastLocationFailure = null;
    service.resetForTest();
    // Midnight, so every default-selection prayer is still ahead of "now" and
    // the card's "next 5" is deterministic regardless of when the suite runs.
    PrayerTimesState.debugNow = () => najafTime();
  });

  tearDown(() {
    PrayerTimesState.debugNow = DateTime.now;
  });

  Position _pos(double latitude, double longitude) => Position(
        latitude: latitude,
        longitude: longitude,
        timestamp: DateTime.now(),
        accuracy: 1,
        altitude: 0,
        altitudeAccuracy: 1,
        heading: 0,
        headingAccuracy: 1,
        speed: 0,
        speedAccuracy: 1,
      );

  /// The top of Home: the header, which holds the city button, over the
  /// card.
  Future<void> pumpCard(WidgetTester tester) {
    return tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            HomeHeader(onOpenSettings: () {}),
            HomePrayerTimesCard(),
          ],
        ),
      ),
    ));
  }

  Future<T> withGeocode<T>(Future<T> Function() body) {
    return http.runWithClient(
      body,
      () => MockClient((request) async => http.Response(
            '{"locality":"Najaf","city":"Najaf","countryCode":"IQ"}',
            200,
          )),
    );
  }

  testWidgets('keeps showing prayer times while a refresh is in flight',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    final gate = Completer<Position>();
    GeolocatorPlatform.instance = _FakeGeolocator(pending: gate.future);

    await pumpCard(tester);
    expect(find.text('Fajr'), findsOneWidget);
    expect(find.textContaining('Najaf'), findsOneWidget);

    await withGeocode(() async {
      unawaited(service.refresh());
      await tester.pump();

      // The whole point: a spinner appears, and nothing else moves.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('Zuhr'), findsOneWidget);
      expect(find.text('Maghrib'), findsOneWidget);
      expect(find.textContaining('Najaf'), findsOneWidget);

      gate.complete(_pos(32.02, 44.34));
      await tester.pumpAndSettle();
    });

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(findTooltip('Change city'), findsOneWidget);
  });

  testWidgets(
      'keeps the times and says why under the city when a refresh '
      'of a day-old reading fails', (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    service.setUpdatedAtForTest(
      DateTime.now().subtract(const Duration(hours: 30)),
    );
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);

    await pumpCard(tester);
    await withGeocode(() => service.refresh());
    await tester.pump();

    expect(find.text('Fajr'), findsOneWidget);
    expect(find.text('Location services are off · 1 day ago'), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
    expect(findTooltip('Change city'), findsOneWidget);
    // In the header, under the city - not on the prayer card.
    expect(
      find.descendant(
        of: find.byType(HomeHeader),
        matching: find.text('Location services are off · 1 day ago'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a failed refresh of a recent reading says nothing',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    service.setUpdatedAtForTest(
      DateTime.now().subtract(const Duration(hours: 2)),
    );
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);

    await pumpCard(tester);
    await withGeocode(() => service.refresh());
    await tester.pump();

    expect(find.text('Fajr'), findsOneWidget);
    expect(find.textContaining('Location services are off'), findsNothing);
  });

  testWidgets('asks which city when the location has never resolved',
      (tester) async {
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);

    await pumpCard(tester);
    expect(find.text('Which city are you in?'), findsOneWidget);
    expect(find.text('Use my location'), findsOneWidget);

    // Must not become an untappable spinner: this card is the only way back
    // once a location fetch has failed.
    await withGeocode(() => service.refresh());
    await tester.pump();

    expect(find.text('Location services are off'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    // And the retry is genuinely wired, not just a label.
    expect(
      tester
          .widget<FilledButton>(find.ancestor(
            of: find.text('Try again'),
            matching: find.byType(FilledButton),
          ))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('"Not now" shrinks the city question to one row, remembered',
      (tester) async {
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);

    await pumpCard(tester);
    expect(find.text('Which city are you in?'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('Which city are you in?'), findsNothing);
    expect(find.text('Use my location'), findsNothing);
    expect(find.text("Choose a city to see today's times."), findsOneWidget);
    expect(SP.prefs.getBool(PrayerTimesState.cityPromptDismissedKey), isTrue);

    // Next launch keeps it small.
    await tester.pumpWidget(const SizedBox());
    await pumpCard(tester);
    expect(find.text('Which city are you in?'), findsNothing);
    expect(find.text("Choose a city to see today's times."), findsOneWidget);
  });

  testWidgets('asks with three answers: location, a city, or not now',
      (tester) async {
    GeolocatorPlatform.instance = _FakeGeolocator();

    await pumpCard(tester);

    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.text('Use my location'), findsOneWidget);
    expect(find.text('Choose city'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });

  group('on iOS, before the location prompt (guideline 5.1.1(iv))', () {
    late bool pending;

    setUp(() {
      pending = true;
      PermissionExplainers.debugLocationPromptPending = () async => pending;
      PermissionExplainers.debugNotificationsAllowed = () async => false;
    });

    tearDown(() {
      PermissionExplainers.debugLocationPromptPending = null;
      PermissionExplainers.debugNotificationsAllowed = null;
    });

    testWidgets('the city question has no Not now while it is unasked',
        (tester) async {
      GeolocatorPlatform.instance = _FakeGeolocator();
      await pumpCard(tester);
      await tester.pump();

      expect(find.text('Which city are you in?'), findsOneWidget);
      expect(find.text('Use my location'), findsOneWidget);
      expect(find.text('Choose city'), findsOneWidget);
      expect(find.text('Not now'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('once iOS has asked, Not now is back', (tester) async {
      pending = false;
      GeolocatorPlatform.instance = _FakeGeolocator();
      await pumpCard(tester);
      await tester.pump();

      expect(find.text('Not now'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  testWidgets('puts the next time up front, counting down, then the rest',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    GeolocatorPlatform.instance = _FakeGeolocator();
    final now = najafTime(13);
    PrayerTimesState.debugNow = () => now;
    // A small phone, where the row after the next time has the least room.
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpCard(tester);

    final readings = nextWidgetPrayerTimeReadings(
      prayerTime: getPrayerTimeObject(),
      latitude: lat!,
      longitude: long!,
      count: selectedWidgetPrayerTimes().length,
      now: now,
      times: selectedWidgetPrayerTimes(),
    );
    // 1 pm in Najaf: Sunset is next, and the row runs on into tomorrow.
    expect(readings.first.time.name, 'Sunset');
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Tomorrow'), findsNothing);
    expect(find.text('next day'), findsNothing);
    expect(
        find.textContaining(RegExp(r'^in \d+h \d\dm \d\ds$')), findsOneWidget);

    // The next time sits above the ones after it, in order.
    final next = tester.getRect(find.text('Sunset'));
    for (final reading in readings.skip(1)) {
      expect(tester.getRect(find.text(reading.time.name)).top,
          greaterThan(next.bottom));
    }
    expect(
      tester.getRect(find.text('Maghrib')).left,
      lessThan(tester.getRect(find.text('Fajr')).left),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('says Tomorrow once every time shown is tomorrow\'s',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    GeolocatorPlatform.instance = _FakeGeolocator();
    // Past Maghrib, the last of the default times.
    PrayerTimesState.debugNow = () => najafTime(22);

    await pumpCard(tester);

    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Up next'), findsNothing);
  });

  testWidgets('the countdown ticks by the second, and is not read aloud',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    GeolocatorPlatform.instance = _FakeGeolocator();
    var now = najafTime(13);
    PrayerTimesState.debugNow = () => now;
    final semantics = tester.ensureSemantics();

    await pumpCard(tester);
    String countdown() =>
        tester.widget<Text>(find.textContaining(RegExp(r'^in \d'))).data!;
    final before = countdown();

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(countdown(), isNot(before));

    expect(
        find.bySemanticsLabel(RegExp(r'^Up next: Sunset, ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^in \d')), findsNothing);
    semantics.dispose();
  });

  testWidgets('the header shows the Hijri date and the city, no greeting',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    hijriDate = 0;
    GeolocatorPlatform.instance = _FakeGeolocator();
    HomeHeader.debugNow = () => najafTime(12);
    addTearDown(() => HomeHeader.debugNow = DateTime.now);

    await pumpCard(tester);

    // 16 June 2024 is 10 Dhul Hijjah 1445.
    expect(find.textContaining(RegExp(r'^10 Dh')), findsOneWidget);
    expect(find.text('EVE OF'), findsNothing);
    expect(find.text('1445 AH'), findsOneWidget);
    expect(find.text('Najaf'), findsOneWidget);
    expect(find.text('Salamun Alaikum'), findsNothing);
    expect(findTooltip('Settings and account'), findsOneWidget);
  });

  testWidgets('after Maghrib the header shows the eve of the next day',
      (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    hijriDate = 0;
    GeolocatorPlatform.instance = _FakeGeolocator();
    HomeHeader.debugNow = () => najafTime(21);
    addTearDown(() => HomeHeader.debugNow = DateTime.now);

    await pumpCard(tester);

    expect(find.text('EVE OF'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^11 Dh')), findsOneWidget);
  });

  testWidgets('with no location the date turns at midnight, not Maghrib',
      (tester) async {
    hijriDate = 0;
    HomeHeader.debugNow = () => DateTime(2024, 6, 16, 21);
    addTearDown(() => HomeHeader.debugNow = DateTime.now);

    await pumpCard(tester);

    expect(find.text('EVE OF'), findsNothing);
    expect(find.textContaining(RegExp(r'^10 Dh')), findsOneWidget);
  });

  testWidgets('discloses the age of a stale reading', (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    service.setUpdatedAtForTest(
      DateTime.now().subtract(const Duration(hours: 30)),
    );
    GeolocatorPlatform.instance = _FakeGeolocator();

    await pumpCard(tester);

    expect(
      find.descendant(
        of: find.byType(HomeHeader),
        matching: find.text('Location from 1 day ago'),
      ),
      findsOneWidget,
    );
    expect(find.text('Update'), findsOneWidget);
  });

  testWidgets('invokes onTap when card is tapped', (tester) async {
    lat = 32.02;
    long = 44.34;
    city = 'Najaf';
    GeolocatorPlatform.instance = _FakeGeolocator();

    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: HomePrayerTimesCard(
          onTap: () {
            tapped = true;
          },
        ),
      ),
    ));

    expect(find.text('Fajr'), findsOneWidget);
    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
  group('the notice about a new prayer method', () {
    setUp(() async {
      ensureTimeZoneDatabaseInitialized();
      tz.setLocalLocation(tz.UTC);
      lat = 32.02;
      long = 44.34;
      city = 'Najaf';
      // The azan question waits its turn; keep it out of the way.
      await SP.prefs.setBool(AzaanOptInService.askedKey, true);
      await setPrayerLocationCountry('IQ');
    });

    tearDown(resetPrayerCalculationMethodForTest);

    testWidgets('is said once to a reader an update moved', (tester) async {
      await notePrayerMethodChangedOnUpdate();
      await pumpCard(tester);
      expect(
        find.text('Prayer times now match the holy shrines'),
        findsOneWidget,
      );

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.text('Prayer times now match the holy shrines'),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox());
      await pumpCard(tester);
      expect(
        find.text('Prayer times now match the holy shrines'),
        findsNothing,
      );
    });

    testWidgets('Change opens the methods, and a choice answers it',
        (tester) async {
      await notePrayerMethodChangedOnUpdate();
      await pumpCard(tester);
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leva Institute, Qum'));
      await tester.pumpAndSettle();

      expect(prayerCalculationMethod.value, PrayerCalculationMethod.jafari);
      expect(
        find.text('Prayer times now match the holy shrines'),
        findsNothing,
      );
    });

    testWidgets('is not said when nothing moved', (tester) async {
      await pumpCard(tester);
      expect(
        find.text('Prayer times now match the holy shrines'),
        findsNothing,
      );
    });
  });

  group('the azan question under the times', () {
    const question = 'Hear the azan at prayer time?';

    setUp(() {
      ensureTimeZoneDatabaseInitialized();
      tz.setLocalLocation(tz.UTC);
      lat = 32.02;
      long = 44.34;
      city = 'Najaf';
    });

    Iterable<OutlineIcon> bells(WidgetTester tester) => tester
        .widgetList<OutlineIcon>(find.byType(OutlineIcon))
        .where((icon) => icon.glyph == OutlineGlyph.bell);

    testWidgets('is asked once there are times, and Not now is final',
        (tester) async {
      await pumpCard(tester);
      expect(find.text(question), findsOneWidget);
      expect(find.text('Fajr'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(find.text(question), findsNothing);
      expect(AzaanOptInService.hasBeenAsked, isTrue);
      expect(AzaanOptInService.isEnabled, isFalse);

      await tester.pumpWidget(const SizedBox());
      await pumpCard(tester);
      expect(find.text(question), findsNothing);
    });

    testWidgets('Turn on azan enables the three it names', (tester) async {
      await pumpCard(tester);

      await tester.tap(find.text('Turn on azan'));
      await tester.pumpAndSettle();

      expect(find.text(question), findsNothing);
      expect(
        AzaanOptInService.allPrayerKeys
            .where((k) => SP.prefs.getBool(k) == true)
            .toSet(),
        AzaanOptInService.defaultEnabledPrayerKeys.toSet(),
      );
      // The card marks none of them: azan lives in Settings, not on Home.
      expect(bells(tester), isEmpty);
    });

    testWidgets('fits a narrow phone with every azan on, and shows no bell',
        (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final key in AzaanOptInService.allPrayerKeys) {
        await SP.prefs.setBool(key, true);
      }
      await SP.prefs.setBool(AzaanOptInService.askedKey, true);
      await pumpCard(tester);
      expect(bells(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('not without times', (tester) async {
      lat = null;
      long = null;
      GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);
      await pumpCard(tester);
      expect(find.text(question), findsNothing);
    });

    testWidgets('not during setup, which asks for itself', (tester) async {
      await SP.prefs.setString(FirstRunSetup.stateKey, FirstRunSetup.pending);
      await pumpCard(tester);
      expect(find.text(question), findsNothing);
    });

    group('on iOS', () {
      late bool allowed;

      setUp(() {
        allowed = false;
        PermissionExplainers.debugLocationPromptPending = () async => false;
        PermissionExplainers.debugNotificationsAllowed = () async => allowed;
      });

      tearDown(() {
        PermissionExplainers.debugLocationPromptPending = null;
        PermissionExplainers.debugNotificationsAllowed = null;
      });

      // Its Not now may not stand before the OS prompt (guideline
      // 5.1.1(iv)); Settings' Azan switch asks instead.
      testWidgets('not before notifications are allowed', (tester) async {
        await pumpCard(tester);
        await tester.pump();
        expect(find.text(question), findsNothing);
        expect(find.text('Fajr'), findsOneWidget);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

      testWidgets('asked once they are', (tester) async {
        allowed = true;
        await pumpCard(tester);
        await tester.pump();
        expect(find.text(question), findsOneWidget);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    });

    testWidgets('not once answered', (tester) async {
      await SP.prefs.setBool(AzaanOptInService.askedKey, true);
      await pumpCard(tester);
      expect(find.text(question), findsNothing);
    });
  });
}

class _FakeGeolocator extends GeolocatorPlatform {
  _FakeGeolocator({
    this.pending,
    this.serviceEnabled = true,
  });

  final Future<Position>? pending;
  final bool serviceEnabled;

  @override
  Future<bool> isLocationServiceEnabled() => Future.value(serviceEnabled);

  @override
  Future<LocationPermission> checkPermission() =>
      Future.value(LocationPermission.always);

  @override
  Future<LocationPermission> requestPermission() =>
      Future.value(LocationPermission.always);

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    final gated = pending;
    if (gated != null) return gated;
    return Future.error(StateError('no position configured'));
  }

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) =>
      Future.value(null);
}
