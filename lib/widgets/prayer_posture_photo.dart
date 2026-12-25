import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/prayer_guide.dart';

/// Worshippers in one posture of the prayer, photographed in the Grand Mosque
/// of Nishapur, Iran.
///
/// The photos show Shia practice: arms down at the sides while standing, and
/// the forehead on a turbah in sajdah. They are never mirrored, in a
/// right-to-left language either. Where they come from is in
/// `docs/PRAYER_GUIDE.md`, "Photos".
class PrayerPosturePhoto extends StatelessWidget {
  const PrayerPosturePhoto({super.key, required this.posture});

  final PrayerPosture posture;

  static String assetPath(PrayerPosture posture) =>
      'assets/prayer_guide_photos/${posture.name}.jpg';

  /// Large enough to see the posture, and the step's words still start on the
  /// first screen of a phone.
  static const double _maxWidth = 320;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.asset(
            assetPath(posture),
            fit: BoxFit.cover,
            // Keeps the last photo up until the next is ready, not a gap.
            gaplessPlayback: true,
            semanticLabel: switch (posture) {
              PrayerPosture.standing => strings.prayerGuidePostureStanding,
              PrayerPosture.takbir => strings.prayerGuidePostureTakbir,
              PrayerPosture.qunut => strings.prayerGuidePostureQunut,
              PrayerPosture.ruku => strings.prayerGuidePostureRuku,
              PrayerPosture.sajdah => strings.prayerGuidePostureSajdah,
              PrayerPosture.sitting => strings.prayerGuidePostureSitting,
            },
          ),
        ),
      ),
    );
  }
}
