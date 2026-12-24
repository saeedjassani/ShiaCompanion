import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/geo_utils.dart';

/// One reading of where the phone is.
class PositionFix {
  const PositionFix({
    required this.point,
    required this.accuracyMetres,
    required this.measuredAt,
  });

  final GeoPoint point;

  /// Radius the phone is probably within.
  final double accuracyMetres;

  final DateTime measuredAt;
}

/// Follows the phone's exact position while the compass is open.
///
/// Separate from [LocationService], whose one coarse fix every half an hour is
/// right for prayer times and useless beside the Kaaba. An interface so that
/// tests can walk around without a GPS.
abstract class PrecisePositionSource {
  /// Whether positions can be read now. Never prompts.
  Future<bool> isAllowed();

  /// Asks for whatever is missing, after a tap: the permission, or the
  /// settings page when the phone will not ask again.
  Future<bool> request();

  Stream<PositionFix> open();
}

class DevicePositionSource implements PrecisePositionSource {
  const DevicePositionSource();

  static bool _granted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  @override
  Future<bool> isAllowed() async {
    try {
      return _granted(await Geolocator.checkPermission()) &&
          await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      debugPrint('Exact position unavailable: $e');
      return false;
    }
  }

  @override
  Future<bool> request() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!kIsWeb) await Geolocator.openLocationSettings();
        return false;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever && !kIsWeb) {
        await Geolocator.openAppSettings();
      }
      return _granted(permission);
    } catch (e) {
      debugPrint('Exact position not granted: $e');
      return false;
    }
  }

  @override
  Stream<PositionFix> open() {
    // No distance filter: someone standing still should still get the better
    // fixes that arrive as the GPS settles.
    final settings = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.best,
            intervalDuration: const Duration(seconds: 1),
          )
        : const LocationSettings(accuracy: LocationAccuracy.best);
    return Geolocator.getPositionStream(locationSettings: settings).map(
      (position) => PositionFix(
        point: GeoPoint(position.latitude, position.longitude),
        accuracyMetres: position.accuracy,
        measuredAt: position.timestamp,
      ),
    );
  }
}
