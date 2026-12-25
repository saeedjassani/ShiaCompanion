import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../theme/shia_colors.dart';

/// A photo to show behind the slideshow's text.
///
/// The files are in `web/slideshow/`, not `assets/`: the website serves them
/// and no app carries them. Where each came from, and how to add one, is in
/// `docs/SLIDESHOW_PHOTOS.md`.
@immutable
class SlideBackground {
  const SlideBackground({
    required this.id,
    required this.label,
    required this.author,
    required this.license,
    required this.commonsFile,
    required this.dim,
    this.imageOverride,
  });

  /// Names its files, and is what the device remembers.
  final String id;
  final String Function(AppLocalizations l10n) label;

  /// Its credit, which the licences ask for.
  final String author;
  final String license;

  /// Its name on Wikimedia Commons, as in the address of its page there.
  final String commonsFile;

  /// How much of the photo the dark over it hides, 0 to 1: as little as keeps
  /// the text readable on its brightest parts
  /// (`scripts/slideshow_photos.py`).
  final double dim;

  /// Stands in for the files in tests, which have no website to ask.
  @visibleForTesting
  final ImageProvider? imageOverride;

  Uri get source =>
      Uri.parse('https://commons.wikimedia.org/wiki/File:$commonsFile');

  ImageProvider get image =>
      imageOverride ?? NetworkImage('/slideshow/$id.jpg');
  ImageProvider get thumbnail =>
      imageOverride ?? NetworkImage('/slideshow/$id-small.jpg');
}

/// Translations and small print over a photo.
const Color slidePhotoTranslation = Color(0xFFF3EADD);
const Color slidePhotoMuted = Color(0xFFE6DACB);

/// The dark halo that lifts text of [fontSize] off a photo.
List<Shadow> slidePhotoShadows(double fontSize) => [
  Shadow(color: const Color(0xE6000000), blurRadius: fontSize * 0.12),
  Shadow(color: const Color(0x99000000), blurRadius: fontSize * 0.5),
];

/// What a photo is dimmed with.
const Color slidePhotoDim = Color(0xFF0E0B08);

/// Shrines, then landscapes. All from Wikimedia Commons.
final List<SlideBackground> slideBackgrounds = [
  SlideBackground(
    id: 'karbala',
    label: (l10n) => l10n.holySiteImamHusayn,
    author: 'Samerhusseini87',
    license: 'CC BY-SA 4.0',
    commonsFile: '%D8%AD%D8%B1%D9%85_%D8%A7%D9%84%D8%A7%D9%85%D8%A7%D9%85_%D8%A7%D9%84%D8%AD%D8%B3%D9%8A%D9%86.jpg',
    dim: 0.55,
  ),
  SlideBackground(
    id: 'najaf',
    label: (l10n) => l10n.holySiteImamAli,
    author: 'AHK AV',
    license: 'CC0',
    commonsFile: 'Ali%27s_shrine_in_the_morning.jpg',
    dim: 0.62,
  ),
  SlideBackground(
    id: 'abbas',
    label: (l10n) => l10n.holySiteAbbas,
    author: 'Sameralhusseini1987',
    license: 'CC BY-SA 4.0',
    commonsFile: '%D8%A7%D9%84%D8%B9%D8%AA%D8%A8%D8%A9_%D8%A7%D9%84%D8%B9%D8%A8%D8%A7%D8%B3%D9%8A%D8%A9.jpg',
    dim: 0.62,
  ),
  SlideBackground(
    id: 'mashhad',
    label: (l10n) => l10n.holySiteImamReza,
    author: 'Mohammad Hosein Tabatabaeian',
    license: 'CC BY-SA 3.0',
    commonsFile: 'Imam_Reza_shrine.jpg',
    dim: 0.58,
  ),
  SlideBackground(
    id: 'qom',
    label: (l10n) => l10n.holySiteFatimaMasuma,
    author: 'Amir Pashaei',
    license: 'CC BY-SA 4.0',
    commonsFile: 'Fatima_Masumeh_Shrine,_Qom,_Iran.jpg',
    dim: 0.66,
  ),
  SlideBackground(
    id: 'mountain',
    label: (l10n) => l10n.slideshowPhotoMountain,
    author: 'Sam Ferrara',
    license: 'CC0',
    commonsFile: 'Matterhorn_sunset_2016_(Unsplash).jpg',
    dim: 0.61,
  ),
  SlideBackground(
    id: 'peaks',
    label: (l10n) => l10n.slideshowPhotoPeaks,
    author: 'Barbara Xia',
    license: 'CC0',
    commonsFile: 'Snowcapped_mountains_(Unsplash).jpg',
    dim: 0.59,
  ),
  SlideBackground(
    id: 'sea',
    label: (l10n) => l10n.slideshowPhotoSea,
    author: 'Jakub Hałun',
    license: 'CC BY 4.0',
    commonsFile: 'Sunset_on_the_sea_in_Komodo_National_Park,_Indonesia,_20250826_1753_3754.jpg',
    dim: 0.61,
  ),
  SlideBackground(
    id: 'stars',
    label: (l10n) => l10n.slideshowPhotoStars,
    author: 'Šime Barešić',
    license: 'CC0',
    commonsFile: 'Milky_way_above_Lake_Sticada,_Croatia_-_Flickr_-_otrow_photography.jpg',
    dim: 0.55,
  ),
];

/// [photo] filling the screen, dimmed for the text over it. It fades in over
/// the plain dark once it has arrived, which is all there is if it never does.
class SlidePhoto extends StatelessWidget {
  const SlidePhoto(this.photo, {super.key});

  final SlideBackground photo;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: photo.image,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            // The last photo stays until the next has loaded.
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, synchronous) =>
                synchronous || still
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 500),
                    child: child,
                  ),
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
          ColoredBox(color: slidePhotoDim.withValues(alpha: photo.dim)),
        ],
      ),
    );
  }
}

/// One background to pick: a plain [color] or a photo's thumbnail.
class SlideBackgroundTile extends StatelessWidget {
  const SlideBackgroundTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.image,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: color ?? colors.well,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: selected
                ? BorderSide(color: colors.accent, width: 3)
                : BorderSide(color: colors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: image == null
                ? null
                : Ink.image(
                    image: image!,
                    fit: BoxFit.cover,
                    onImageError: (_, _) {},
                  ),
          ),
        ),
      ),
    );
  }
}
