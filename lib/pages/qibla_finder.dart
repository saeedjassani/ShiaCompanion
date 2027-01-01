import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../data/holy_sites.dart';
import '../models/compass_reading.dart';
import '../services/analytics_service.dart';
import '../services/compass_service.dart';
import '../services/location_service.dart';
import '../services/precise_position_source.dart';
import '../utils/bearing_certainty.dart';
import '../utils/geo_utils.dart';
import '../utils/geomagnetism.dart';
import '../utils/shared_preferences.dart';
import '../theme/shia_colors.dart';
import '../widgets/outline_icon.dart';
import '../widgets/choice_sheet.dart';
import '../widgets/page_chrome.dart';
import '../widgets/qibla_compass_dial.dart';
import '../widgets/responsive_content.dart' show ScreenClass;
import '../l10n/l10n.dart';
import 'city_picker.dart';

/// A real compass, pointed at the Kaaba or at any of the shrines in
/// [allHolySites].
///
/// This replaces a web view around a third-party qibla page. The arithmetic was
/// never the hard part — [qiblaBearingDegrees] already existed for the flight
/// screen — so what the web view was really buying was the sensor plumbing,
/// and that is what the three pieces below provide: a heading from
/// [CompassSource], a declination correction from [magneticDeclinationDegrees]
/// so magnetic readings can be compared against true bearings, and a dial to
/// draw the result on.
class QiblaFinder extends StatefulWidget {
  const QiblaFinder({
    super.key,
    this.compassSource,
    this.positionSource,
    this.initialTarget,
  });

  /// Injected by tests, which have no magnetometer to read.
  final CompassSource? compassSource;

  /// Injected by tests, which have no GPS either.
  final PrecisePositionSource? positionSource;

  /// What to point at instead of the saved choice: the shrine the Ziyarat
  /// Guide was showing. Not saved; picking another target still is.
  final HolySite? initialTarget;

  @override
  State<QiblaFinder> createState() => _QiblaFinderState();
}

/// What the compass is doing, and therefore what the screen has to say about it.
enum _CompassStatus {
  /// Listening, but nothing has arrived yet.
  waiting,

  /// Readings are flowing.
  live,

  /// iOS Safari, waiting for the user to tap and grant sensor access.
  permissionRequired,

  /// Asked and refused.
  permissionDenied,

  /// No compass here — desktop, or a phone with no magnetometer.
  unavailable,
}

class _QiblaFinderState extends State<QiblaFinder> {
  /// Key the chosen destination is persisted under. Ids, not names, so a
  /// reworded entry does not silently reset everybody's choice.
  static const String _targetPreferenceKey = 'qibla_target_site';

  /// How long to wait for a first reading before concluding there is no
  /// compass. Long enough for a cold magnetometer on a slow phone, short
  /// enough that a desktop user is not left staring at a spinner.
  static const Duration _firstReadingGrace = Duration(seconds: 4);

  /// Within this many degrees of the target counts as facing it. Tighter than
  /// this and the readout would flicker on ordinary hand tremor; looser and it
  /// would claim success while visibly off.
  static const double _alignmentToleranceDegrees = 4.0;

  /// Fraction of each new reading folded into the displayed heading. The
  /// sensor is noisy at rest and this is a cheap low-pass — high enough to
  /// still feel immediate when the user turns.
  static const double _smoothing = 0.25;

  /// Claimed error, in degrees, above which a reading counts as coarse.
  ///
  /// Android only ever says 15, 30 or 45 (the sensor framework's high,
  /// medium and low), and medium is where most phones sit most of the time,
  /// so only low should warn. Core Location's figure is continuous and climbs
  /// into the twenties whenever the phone is tilted, which is not a reason to
  /// interrupt someone lining it up either.
  static const double _coarseAccuracyDegrees = 30;

  /// How long readings must stay coarse before the calibration card shows.
  /// One coarse sample is routine - a tilt, a passing car - and a card that
  /// flickers in on each one cries wolf.
  static const Duration _calibrationShowDelay = Duration(seconds: 3);

  /// The same, once the card has already come and gone: someone who has just
  /// calibrated should not be asked again a moment later over a wobble.
  static const Duration _calibrationReshowDelay = Duration(seconds: 10);

  /// How long readings must stay fine before the card goes away again.
  static const Duration _calibrationHideDelay = Duration(milliseconds: 1500);

  /// How long to wait for an exact position before saying it is not coming.
  static const Duration _firstFixGrace = Duration(seconds: 10);

  /// The first position a phone hands over is often one it remembered, from
  /// wherever it last looked. One older than [_rememberedFixAge] is held back
  /// for [_rememberedFixHold], to give a real one the chance to arrive.
  static const Duration _rememberedFixAge = Duration(seconds: 15);
  static const Duration _rememberedFixHold = Duration(seconds: 5);

  /// How long a good position outranks a much rougher one arriving after it.
  /// Indoors the phone alternates between GPS and Wi-Fi, and following every
  /// Wi-Fi fix would swing the needle about.
  static const Duration _goodFixLife = Duration(seconds: 15);

  late final CompassSource _compass;
  late final PrecisePositionSource _positionSource;
  late final AppLifecycleListener _lifecycle;

  /// The phone's own position, followed while the page is open. Null until it
  /// is known, when the location stored for prayer times stands in for it.
  PositionFix? _fix;
  DateTime? _fixReceivedAt;
  PositionFix? _heldFix;
  StreamSubscription<PositionFix>? _positions;
  bool _startingPositions = false;
  bool _fixOverdue = false;
  Timer? _fixTimer;
  Timer? _heldFixTimer;
  final LocationService _location = LocationService.instance;

  /// Heading in degrees clockwise from *true* north, already smoothed.
  ///
  /// A notifier rather than state because readings arrive around 30 times a
  /// second: this way the dial and the readout repaint and the rest of the
  /// page — cards, picker, notices — does not.
  final ValueNotifier<double> _heading = ValueNotifier<double>(0);

  StreamSubscription<CompassReading>? _subscription;
  Timer? _firstReadingTimer;
  _CompassStatus _status = _CompassStatus.waiting;
  double? _accuracyDegrees;
  bool _hasHeading = false;

  /// Whether the latest reading was coarse, and whether the calibration card
  /// is up. Kept apart so the card follows the readings with a lag either
  /// way, through [_calibrationTimer], instead of sample by sample.
  bool _readingIsCoarse = false;
  bool _showCalibration = false;
  bool _calibrationShownBefore = false;
  Timer? _calibrationTimer;
  bool _wasAligned = false;

  HolySite _target = kaaba;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Qibla Finder'));
    _compass = widget.compassSource ?? const PlatformCompassSource();
    _target =
        widget.initialTarget ??
        holySiteById(
          SP.isInitialized ? SP.prefs.getString(_targetPreferenceKey) : null,
        );
    _location.addListener(_onLocationChanged);
    // Quietly, with no dialogs: the screen has plenty to show while this runs,
    // and an unprompted permission sheet on open is hostile.
    unawaited(_location.refreshIfStale());
    _positionSource = widget.positionSource ?? const DevicePositionSource();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_startPositions()),
      // GPS is expensive: only while someone is looking.
      onPause: _stopPositions,
    );
    unawaited(_startPositions());
    _start();
  }

  @override
  void dispose() {
    _firstReadingTimer?.cancel();
    _calibrationTimer?.cancel();
    unawaited(_subscription?.cancel());
    _lifecycle.dispose();
    _stopPositions();
    _location.removeListener(_onLocationChanged);
    _heading.dispose();
    super.dispose();
  }

  void _onLocationChanged() {
    // Coordinates move the target bearing and the declination, both of which
    // are read during build.
    if (mounted) setState(() {});
  }

  /// Follows the phone's exact position, if the app is already allowed it.
  Future<void> _startPositions() async {
    if (_positions != null || _startingPositions) return;
    _startingPositions = true;
    final allowed = await _positionSource.isAllowed();
    _startingPositions = false;
    if (!mounted || !allowed) return;

    // Back from the background: they may have walked on since.
    final receivedAt = _fixReceivedAt;
    if (receivedAt != null &&
        DateTime.now().difference(receivedAt) > _goodFixLife) {
      _fix = null;
    }
    final openedAt = DateTime.now();
    setState(() {
      _fixOverdue = false;
      _positions = _positionSource.open().listen(
        (fix) => _onFix(fix, openedAt),
        onError: (Object error) {
          debugPrint('Exact position lost: $error');
          _stopPositions();
          if (mounted) setState(() => _fix = null);
        },
      );
    });
    _fixTimer = Timer(_firstFixGrace, () {
      if (mounted && _fix == null) setState(() => _fixOverdue = true);
    });
  }

  void _stopPositions() {
    _fixTimer?.cancel();
    _heldFixTimer?.cancel();
    _heldFixTimer = null;
    _heldFix = null;
    unawaited(_positions?.cancel());
    _positions = null;
  }

  void _onFix(PositionFix fix, DateTime openedAt) {
    if (!mounted) return;
    final now = DateTime.now();
    // Only at the start: a phone whose clock is wrong stamps every position
    // as old, and still has to get a direction.
    final remembered = now.difference(fix.measuredAt) > _rememberedFixAge;
    if (remembered && now.difference(openedAt) < _rememberedFixHold) {
      if (_fix != null) return;
      _heldFix = fix;
      _heldFixTimer ??= Timer(_rememberedFixHold, () {
        final held = _heldFix;
        if (mounted && _fix == null && held != null) _useFix(held);
      });
      return;
    }

    final current = _fix;
    final receivedAt = _fixReceivedAt;
    if (current != null &&
        receivedAt != null &&
        fix.accuracyMetres > current.accuracyMetres * 2 &&
        now.difference(receivedAt) < _goodFixLife) {
      return;
    }
    _useFix(fix);
  }

  void _useFix(PositionFix fix) {
    setState(() {
      _fix = fix;
      _fixReceivedAt = DateTime.now();
      _heldFix = null;
      _fixOverdue = false;
    });
    if (_hasHeading) _reportAlignment();
  }

  void _start() {
    if (_compass.requiresPermission) {
      setState(() => _status = _CompassStatus.permissionRequired);
      return;
    }
    _listen();
  }

  void _listen() {
    final stream = _compass.open();
    if (stream == null) {
      setState(() => _status = _CompassStatus.unavailable);
      return;
    }

    setState(() => _status = _CompassStatus.waiting);
    _subscription = stream.listen(_onReading, onError: (Object _) {});
    _firstReadingTimer?.cancel();
    _firstReadingTimer = Timer(_firstReadingGrace, () {
      if (!mounted || _hasHeading) return;
      setState(() => _status = _CompassStatus.unavailable);
    });
  }

  Future<void> _grantPermission() async {
    final granted = await _compass.requestPermission();
    if (!mounted) return;
    if (!granted) {
      setState(() => _status = _CompassStatus.permissionDenied);
      return;
    }
    _listen();
  }

  void _onReading(CompassReading reading) {
    final trueHeading = reading.reference == NorthReference.geographic
        ? reading.headingDegrees
        : normalizeBearing(reading.headingDegrees + _declination);

    if (!_hasHeading) {
      _heading.value = trueHeading;
    } else {
      // Interpolate along the shortest arc, so a reading that crosses north
      // does not send the dial the long way round through south.
      final step = relativeBearingDegrees(_heading.value, trueHeading);
      _heading.value = normalizeBearing(_heading.value + step * _smoothing);
    }

    // Not a rebuild on its own: Core Location's figure changes with nearly
    // every sample. The card reads it when it next builds.
    _accuracyDegrees = reading.accuracyDegrees;
    if (!_hasHeading || _status != _CompassStatus.live) {
      setState(() {
        _hasHeading = true;
        _status = _CompassStatus.live;
      });
    }

    _trackCalibration(reading.accuracyDegrees);
    _reportAlignment();
  }

  /// Shows the calibration card once readings have been coarse for a while,
  /// and takes it away once they have been fine for a while.
  void _trackCalibration(double? accuracy) {
    final coarse = accuracy != null && accuracy > _coarseAccuracyDegrees;
    if (coarse == _readingIsCoarse) return;
    _readingIsCoarse = coarse;
    _calibrationTimer?.cancel();
    _calibrationTimer = null;
    // Already showing what the readings say: nothing to wait for.
    if (coarse == _showCalibration) return;

    final delay = !coarse
        ? _calibrationHideDelay
        : _calibrationShownBefore
        ? _calibrationReshowDelay
        : _calibrationShowDelay;
    _calibrationTimer = Timer(delay, () {
      _calibrationTimer = null;
      if (!mounted) return;
      setState(() {
        _showCalibration = coarse;
        if (coarse) _calibrationShownBefore = true;
      });
    });
  }

  /// One short buzz the moment the needle lines up, so the phone can be held
  /// at prayer height rather than stared at.
  void _reportAlignment() {
    final bearing = _targetBearing;
    if (bearing == null) {
      _wasAligned = false;
      return;
    }

    final aligned =
        relativeBearingDegrees(_heading.value, bearing).abs() <=
        _alignmentToleranceDegrees;
    if (aligned == _wasAligned) return;
    _wasAligned = aligned;
    if (aligned && !kIsWeb) unawaited(HapticFeedback.mediumImpact());
  }

  /// Where the phone is. Its own position wins even over a city chosen by
  /// name: the heading it is compared with is the phone's, not the city's.
  GeoPoint? get _here => _fix?.point ?? _storedLocation;

  GeoPoint? get _storedLocation {
    final latitude = lat;
    final longitude = long;
    if (latitude == null || longitude == null) return null;
    return GeoPoint(latitude, longitude);
  }

  /// Local magnetic declination, or zero when we have nowhere to evaluate it.
  /// Zero is also the honest answer in that case: with no coordinates there is
  /// no target bearing either, so nothing is being compared against anything.
  double get _declination {
    final here = _here;
    return here == null ? 0 : magneticDeclinationDegrees(here);
  }

  /// How far [_here] may be from where the reader really is.
  double get _accuracyMetres {
    final fix = _fix;
    if (fix != null) return fix.accuracyMetres;
    if (_location.isManual) return chosenCityAccuracyMetres;
    final updatedAt = _location.updatedAt;
    return storedFixAccuracyMetres(
      updatedAt == null ? null : DateTime.now().difference(updatedAt),
    );
  }

  /// The bearing of [site], or null when we are too unsure of where the
  /// reader stands to give one (see [bearingUncertaintyDegrees]).
  double? _bearingOf(HolySite site) {
    final here = _here;
    if (here == null) return null;
    final uncertainty = bearingUncertaintyDegrees(
      distanceMetres: greatCircleDistanceKm(here, site.location) * 1000,
      accuracyMetres: _accuracyMetres,
    );
    if (uncertainty > maxBearingUncertaintyDegrees) return null;
    return initialBearingDegrees(here, site.location);
  }

  double? get _targetBearing => _bearingOf(_target);

  /// Whether there is a location, but not one good enough to point from.
  bool get _needsExactLocation => _here != null && _targetBearing == null;

  double? get _qiblaBearing {
    return _target.id == kaaba.id ? null : _bearingOf(kaaba);
  }

  double? get _distanceKm {
    final here = _here;
    return here == null ? null : greatCircleDistanceKm(here, _target.location);
  }

  bool get _isLive => _status == _CompassStatus.live;

  Future<void> _pickTarget() async {
    final chosen = await showRevampSheet<HolySite>(
      context,
      title: context.l10n.qiblaPointTowards,
      builder: (context) => _HolySitePicker(selected: _target, from: _here),
    );
    if (chosen == null || !mounted) return;

    setState(() {
      _target = chosen;
      // The old target's alignment says nothing about the new one, and leaving
      // it set would swallow the buzz when the needle lines up again.
      _wasAligned = false;
    });
    if (SP.isInitialized) {
      unawaited(SP.prefs.setString(_targetPreferenceKey, chosen.id));
    }
    unawaited(
      AnalyticsService.feature(
        'qibla_target_changed',
        label: 'Qibla target changed',
        parameters: {'target': chosen.id},
      ),
    );
  }

  Future<void> _chooseCity() async {
    await chooseCityFlow(context);
    if (mounted) setState(() {});
  }

  Future<void> _refreshLocation() async {
    // A chosen city is never refreshed by GPS, so for one the button changes
    // the city instead of doing nothing.
    if (_location.isManual) {
      await chooseCityFlow(context);
    } else {
      await _location.refresh(context: context);
      await _startPositions();
    }
    if (mounted) setState(() {});
  }

  Future<void> _useExactLocation() async {
    if (await _positionSource.request()) await _startPositions();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final gutter = pageGutter(context, maxWidth: widePageWidth);

    final target = _TargetCard(target: _target, onTap: _pickTarget);
    // Location and permission come first: until they are sorted, the dial
    // below cannot be trusted.
    final notices = _notices();
    final roughLocation = _roughLocationNotice();
    final calibration = _calibrationNotice();
    final dial = ValueListenableBuilder<double>(
      valueListenable: _heading,
      builder: (context, heading, _) => QiblaCompassDial(
        headingDegrees: _isLive ? heading : 0,
        targetBearingDegrees: _targetBearing,
        qiblaBearingDegrees: _qiblaBearing,
        targetLabel: _target.displayCity(context.l10n),
        isAligned: _isLive && _isAlignedAt(heading),
        isLive: _isLive,
      ),
    );
    final instruction = ValueListenableBuilder<double>(
      valueListenable: _heading,
      builder: (context, heading, _) => _TurnInstruction(
        target: _target,
        targetBearing: _targetBearing,
        headingDegrees: heading,
        isLive: _isLive,
        isAligned: _isAlignedAt(heading),
        isFindingLocation: _needsExactLocation && _positions != null,
      ),
    );
    final stats = ValueListenableBuilder<double>(
      valueListenable: _heading,
      builder: (context, heading, _) => _StatsRow(
        // As unknown as the direction, when that is not known either.
        distanceKm: _needsExactLocation ? null : _distanceKm,
        isExact: _fix != null,
        targetBearing: _targetBearing,
        headingDegrees: _isLive ? heading : null,
      ),
    );
    final locationStrip = _LocationStrip(
      location: _location,
      here: _here,
      // The stored place name, unless the phone turns out to be elsewhere.
      placeName:
          _fix != null &&
              _storedLocation != null &&
              greatCircleDistanceKm(_fix!.point, _storedLocation!) >
                  cityLabelReuseRadiusKm
          ? null
          : city,
      liveAccuracyMetres: _fix?.accuracyMetres,
      onRefresh: _refreshLocation,
    );

    Widget column(List<Widget> children, {double spacing = 14}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: spacing),
          children[i],
        ],
      ],
    );

    return LargeTitlePage(
      title: context.l10n.qiblaPageTitle,
      maxWidth: widePageWidth,
      actions: [
        RoundIconButton(
          label: context.l10n.qiblaAboutCompass,
          icon: OutlineIcon(OutlineGlyph.info, size: 22, color: colors.accent),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => _AboutCompassDialog(
              declination: _here == null ? null : _declination,
            ),
          ),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: gutter,
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // A desktop or a tablet on its side: the dial and what it
                // says on the left, the rest beside it.
                if (WideColumns.splits(constraints.maxWidth)) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: column([
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: dial,
                            ),
                          ),
                          instruction,
                        ]),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: column([
                          target,
                          ...notices,
                          ?roughLocation,
                          ?calibration,
                          stats,
                          locationStrip,
                        ]),
                      ),
                    ],
                  );
                }
                return column([
                  target,
                  ...notices,
                  Center(
                    child: ConstrainedBox(
                      // Bigger on a tablet, which has the room.
                      constraints: BoxConstraints(
                        maxWidth: ScreenClass.of(context).isPhone ? 300 : 380,
                      ),
                      child: dial,
                    ),
                  ),
                  instruction,
                  ?roughLocation,
                  ?calibration,
                  stats,
                  locationStrip,
                ]);
              },
            ),
          ),
        ),
      ],
    );
  }

  bool _isAlignedAt(double heading) {
    final bearing = _targetBearing;
    if (bearing == null) return false;
    return relativeBearingDegrees(heading, bearing).abs() <=
        _alignmentToleranceDegrees;
  }

  List<Widget> _notices() {
    final notices = <Widget>[];

    if (_here == null) {
      notices.add(
        _NoticeCard(
          icon: Icons.location_off_outlined,
          title: context.l10n.qiblaLocationNeeded,
          body: context.l10n.qiblaLocationNeededBody,
          action: _location.isRefreshing
              ? null
              : context.l10n.qiblaUseMyLocation,
          onAction: _refreshLocation,
          // For someone who would rather not share their location at all.
          secondaryAction: context.l10n.prayerChooseCity,
          onSecondaryAction: _chooseCity,
        ),
      );
    }

    if (_needsExactLocation && _positions == null) {
      notices.add(
        _NoticeCard(
          icon: Icons.location_searching,
          title: context.l10n.qiblaExactLocationNeeded,
          body: context.l10n.qiblaExactLocationNeededBody(
            _target.displayName(context.l10n),
          ),
          action: context.l10n.qiblaUseMyLocation,
          onAction: _useExactLocation,
        ),
      );
    }

    switch (_status) {
      case _CompassStatus.permissionRequired:
        notices.add(
          _NoticeCard(
            icon: Icons.explore_outlined,
            title: context.l10n.qiblaTurnOnCompass,
            body: context.l10n.qiblaTurnOnCompassBody,
            action: context.l10n.qiblaAllowCompass,
            onAction: _grantPermission,
          ),
        );
      case _CompassStatus.permissionDenied:
        notices.add(
          _NoticeCard(
            icon: Icons.explore_off_outlined,
            title: context.l10n.qiblaCompassBlocked,
            body: context.l10n.qiblaCompassBlockedBody,
          ),
        );
      case _CompassStatus.unavailable:
        notices.add(
          _NoticeCard(
            icon: Icons.explore_off_outlined,
            title: context.l10n.qiblaNoCompass,
            body: context.l10n.qiblaNoCompassBody,
          ),
        );
      case _CompassStatus.waiting:
      case _CompassStatus.live:
        break;
    }

    return notices;
  }

  /// Why there is no direction although the phone's position is being
  /// followed: it is too rough, or is not arriving. Below the dial for the
  /// same reason as [_calibrationNotice].
  Widget? _roughLocationNotice() {
    if (!_needsExactLocation || _positions == null) return null;
    if (_fix == null && !_fixOverdue) return null;
    return _NoticeCard(
      icon: Icons.location_searching,
      title: context.l10n.qiblaExactLocationNeeded,
      body: context.l10n.qiblaRoughLocationBody(
        _target.displayName(context.l10n),
        formatDistanceKm(_accuracyMetres / 1000, exact: true),
      ),
    );
  }

  /// Asks for a figure of eight when readings have stayed coarse. Kept out of
  /// [_notices], which sit above the dial: this one comes and goes while the
  /// phone is being turned, and above the dial it would shove the dial down
  /// just as the needle lined up.
  Widget? _calibrationNotice() {
    if (!_isLive || !_showCalibration) return null;
    final accuracy = _accuracyDegrees;
    return _NoticeCard(
      icon: Icons.refresh,
      title: context.l10n.qiblaNeedsCalibrating,
      body: context.l10n.qiblaNeedsCalibratingBody(
        math.max(accuracy ?? 0, _coarseAccuracyDegrees).round(),
      ),
    );
  }
}

/// Where the reading is being taken from, and a way to update it.
class _LocationStrip extends StatelessWidget {
  const _LocationStrip({
    required this.location,
    required this.here,
    required this.placeName,
    required this.liveAccuracyMetres,
    required this.onRefresh,
  });

  final LocationService location;
  final GeoPoint? here;
  final String? placeName;

  /// Set while the phone's position is being followed, when there is nothing
  /// to update by hand.
  final double? liveAccuracyMetres;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final label = here == null
        ? context.l10n.qiblaLocationUnknown
        : [
                placeName,
                if (liveAccuracyMetres case final accuracy?)
                  context.l10n.qiblaLiveLocation(
                    formatDistanceKm(accuracy / 1000, exact: true),
                  )
                else
                  formatCoordinates(here!),
              ]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .join(beforeNumberSeparator);

    return Row(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: OutlineIcon(
            OutlineGlyph.pin,
            size: 18,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: ShiaText.caption.copyWith(color: colors.textMuted),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (liveAccuracyMetres != null)
          const SizedBox(height: 44)
        else if (location.isRefreshing)
          const SizedBox.square(
            dimension: 44,
            child: Center(
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else
          PageTextAction(
            label: location.isManual
                ? context.l10n.cityChangeCity
                : context.l10n.qiblaUpdateLocation,
            onPressed: onRefresh,
          ),
      ],
    );
  }
}

/// The destination the needle points at, and the way to change it.
class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.target, required this.onTap});

  final HolySite target;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);

    return Semantics(
      button: true,
      label:
          '${l10n.qiblaPointingTowards} '
          '${l10n.qiblaTargetIn(target.displayName(l10n), target.displayCity(l10n))}',
      hint: l10n.qiblaChangeTarget,
      excludeSemantics: true,
      onTap: onTap,
      child: CardList(
        children: [
          CardListRow(
            first: true,
            last: true,
            minHeight: 56,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.qiblaPointingTowards,
                  style: ShiaText.caption.copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.qiblaTargetIn(
                    target.displayName(l10n),
                    target.displayCity(l10n),
                  ),
                  style: ShiaText.cardTitle.copyWith(color: colors.text),
                ),
              ],
            ),
            trailing: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: Text(
                l10n.qiblaChange,
                style: ShiaText.secondary.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

/// The one line the user is actually reading: which way to turn.
class _TurnInstruction extends StatelessWidget {
  const _TurnInstruction({
    required this.target,
    required this.targetBearing,
    required this.headingDegrees,
    required this.isLive,
    required this.isAligned,
    required this.isFindingLocation,
  });

  final HolySite target;
  final double? targetBearing;
  final double headingDegrees;
  final bool isLive;
  final bool isAligned;

  /// A location is known, and a more exact one is on its way.
  final bool isFindingLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final bearing = targetBearing;

    late final String message;
    late final Color color;
    String? hint;

    if (bearing == null) {
      message = isFindingLocation
          ? l10n.qiblaFindingExactLocation
          : l10n.qiblaWaitingForLocation;
      color = colors.textMuted;
    } else if (!isLive) {
      message = l10n.qiblaBearingFromNorth(
        target.displayName(l10n),
        formatBearing(bearing),
      );
      color = colors.text;
    } else if (isAligned) {
      message = l10n.qiblaFacing(target.displayName(l10n));
      color = colors.success;
    } else {
      final offset = relativeBearingDegrees(headingDegrees, bearing);
      message = offset > 0
          ? l10n.qiblaTurnRight(offset.abs().round())
          : l10n.qiblaTurnLeft(offset.abs().round());
      color = colors.text;
      hint = l10n.qiblaHoldFlat;
    }

    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: ShiaText.largeTitle.copyWith(
              fontSize: 28,
              height: 34 / 28,
              color: color,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: ShiaText.secondary.copyWith(color: colors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.distanceKm,
    required this.isExact,
    required this.targetBearing,
    required this.headingDegrees,
  });

  final double? distanceKm;

  /// Whether the distance is good to the metre.
  final bool isExact;
  final double? targetBearing;
  final double? headingDegrees;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _Stat(
            label: l10n.qiblaDistance,
            value: distanceKm == null
                ? '—'
                : formatDistanceKm(distanceKm!, exact: isExact),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Stat(
            label: l10n.qiblaDirection,
            value: targetBearing == null ? '—' : formatBearing(targetBearing!),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Stat(
            label: l10n.qiblaYouFace,
            value: headingDegrees == null
                ? '—'
                : formatBearing(headingDegrees!),
          ),
        ),
      ],
    );
  }
}

/// One of the three tiles under the instruction.
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: ShiaText.caption.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: ShiaText.cardTitle.copyWith(color: colors.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
    this.secondaryAction,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final Future<void> Function()? onAction;

  /// A quieter second answer beside [action].
  final String? secondaryAction;
  final Future<void> Function()? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(SliverCardList.radius),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.well,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: colors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ShiaText.cardTitle.copyWith(color: colors.text),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: ShiaText.secondary.copyWith(color: colors.textMuted),
                ),
                if (action != null || secondaryAction != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (action != null)
                        PageButton(
                          label: action!,
                          onPressed: onAction == null
                              ? null
                              : () => onAction!(),
                        ),
                      if (secondaryAction != null)
                        TextButton(
                          onPressed: onSecondaryAction == null
                              ? null
                              : () => onSecondaryAction!(),
                          child: Text(secondaryAction!),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Full list of destinations, with how far each one is from here.
class _HolySitePicker extends StatelessWidget {
  const _HolySitePicker({required this.selected, required this.from});

  final HolySite selected;
  final GeoPoint? from;

  @override
  Widget build(BuildContext context) {
    final others = otherHolySites;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardList(
          children: [
            _SiteTile(
              site: kaaba,
              selected: selected,
              from: from,
              first: true,
              last: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        GroupLabel(context.l10n.menuZiyarats),
        const SizedBox(height: 8),
        CardList(
          children: [
            for (final (i, site) in others.indexed)
              _SiteTile(
                site: site,
                selected: selected,
                from: from,
                first: i == 0,
                last: i == others.length - 1,
              ),
          ],
        ),
      ],
    );
  }
}

class _SiteTile extends StatelessWidget {
  const _SiteTile({
    required this.site,
    required this.selected,
    required this.from,
    this.first = false,
    this.last = false,
  });

  final HolySite site;
  final HolySite selected;
  final GeoPoint? from;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final isSelected = site.id == selected.id;
    final origin = from;

    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        child: CardListRow(
          first: first,
          last: last,
          onTap: () => Navigator.of(context).pop(site),
          leading: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? colors.accent : colors.well,
              shape: BoxShape.circle,
            ),
            child: isSelected
                ? OutlineIcon(
                    OutlineGlyph.check,
                    size: 20,
                    color: colors.onAccent,
                    strokeWidth: 2.4,
                  )
                : OutlineIcon(OutlineGlyph.pin, size: 20, color: colors.accent),
          ),
          title: Text(
            site.displayName(context.l10n),
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          subtitle: Text(site.displayPlace(context.l10n)),
          trailing: origin == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatDistanceKm(
                          greatCircleDistanceKm(origin, site.location),
                        ),
                        style: ShiaText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        compassLabel(
                          initialBearingDegrees(origin, site.location),
                        ),
                        style: ShiaText.caption.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _AboutCompassDialog extends StatelessWidget {
  const _AboutCompassDialog({required this.declination});

  /// Local magnetic declination, or null when there is no location to compute
  /// it for.
  final double? declination;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final declination = this.declination;

    return AlertDialog(
      title: Text(context.l10n.qiblaAboutCompass),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.qiblaGreatCircleBody,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 14),
            Text(
              declination == null
                  ? context.l10n.qiblaDeclinationUnknownBody
                  : declination >= 0
                  ? context.l10n.qiblaDeclinationEast(
                      localizeDigits(declination.abs().toStringAsFixed(1)),
                    )
                  : context.l10n.qiblaDeclinationWest(
                      localizeDigits(declination.abs().toStringAsFixed(1)),
                    ),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.qiblaSteadyReadingBody,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonClose),
        ),
      ],
    );
  }
}

/// `1,204 km` — whole kilometres, grouped, since nothing here is precise to
/// better than the width of a city and a decimal would imply otherwise. Below
/// one, metres if the position is [exact] and `Here` if it is not.
String formatDistanceKm(double kilometres, {bool exact = false}) {
  if (exact && kilometres < 1) {
    return L10n.current.ziyaratGuideMapMetres(
      NumberFormat.decimalPattern().format(
        math.min(999, (kilometres * 1000).round()),
      ),
    );
  }
  if (kilometres < 1) return L10n.current.qiblaDistanceHere;
  return L10n.current.distanceKm(
    NumberFormat.decimalPattern().format(kilometres.round()),
  );
}
