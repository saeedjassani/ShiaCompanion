import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The revamp's line icons for everything that is not content: drawn on a
/// 24-unit grid with round caps and joins, path for path as in the agreed
/// mockups. Content keeps the [HomeGlyph] and [PrayerGlyph] painters.
enum OutlineGlyph {
  home,
  heart,
  search,
  profile,
  calendar,
  calendarCheck,
  compass,
  grid,
  share,
  pin,
  chevronDown,
  chevronLeft,
  chevronRight,
  playlist,
  plane,
  stats,
  sliders,
  plus,
  minus,
  dragHandle,
  check,
  close,
  history,
  folder,
  clock,
  arrowRight,
  playlistAdd,
  speaker,
  play,
  pause,
  download,
  more,
  trash,
  repeat,
  flame,
  info,
  alert,
  cloud,
  cloudCheck,
  logOut,
  bookmark,
  copy,
  link,
  bell,
  moon,
  globe,
  lines,
  star,
  mail,
  code,
  undo,
  reset,
  alarm,
  eye,
  pencil,
  slideshow,
  autoScroll,
  expand,
  collapse,
  checklist,
  people,
  reciter,
}

class OutlineIcon extends StatelessWidget {
  const OutlineIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    required this.color,
    this.strokeWidth = 1.8,
    this.filled = false,
  });

  final OutlineGlyph glyph;
  final double size;
  final Color color;

  /// In grid units; scales with [size].
  final double strokeWidth;

  /// Fills the shape as well as outlining it (a favourite's heart).
  final bool filled;

  /// Glyphs that point along the reading direction (forward/back). In a
  /// right-to-left layout they are mirrored, the way Material's directional
  /// icons are; callers always pass the left-to-right meaning.
  static const _directional = {
    OutlineGlyph.chevronLeft,
    OutlineGlyph.chevronRight,
    OutlineGlyph.arrowRight,
  };

  @override
  Widget build(BuildContext context) {
    final flip =
        _directional.contains(glyph) &&
        Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(
      flipX: flip,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _OutlinePainter(glyph, color, strokeWidth, filled),
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter(this.glyph, this.color, this.strokeWidth, this.filled);

  final OutlineGlyph glyph;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = _path(glyph);
    if (filled) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(path, paint);
  }

  static Path _line(double x1, double y1, double x2, double y2) => Path()
    ..moveTo(x1, y1)
    ..lineTo(x2, y2);

  static Path _circle(double cx, double cy, double r) =>
      Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

  static Path _calendar() => Path()
    ..addRRect(RRect.fromLTRBR(4, 5, 20, 20, const Radius.circular(2.5)))
    ..addPath(_line(4, 10, 20, 10), Offset.zero)
    ..addPath(_line(8, 3, 8, 7), Offset.zero)
    ..addPath(_line(16, 3, 16, 7), Offset.zero);

  /// Three puffs on a flat base, as one outline.
  static Path _cloud() =>
      [
        _circle(16.5, 14.5, 4),
        _circle(12, 10.5, 5),
        Path()..addRect(const Rect.fromLTRB(8, 14.5, 16.5, 18.5)),
      ].fold(
        _circle(8, 14.5, 4),
        (cloud, part) => Path.combine(PathOperation.union, cloud, part),
      );

  static Path _path(OutlineGlyph glyph) {
    switch (glyph) {
      case OutlineGlyph.home:
        return Path()
          ..moveTo(4, 11)
          ..lineTo(12, 4)
          ..lineTo(20, 11)
          ..lineTo(20, 19.5)
          ..arcToPoint(
            const Offset(18.5, 21),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(15, 21)
          ..lineTo(15, 15)
          ..lineTo(9, 15)
          ..lineTo(9, 21)
          ..lineTo(5.5, 21)
          ..arcToPoint(
            const Offset(4, 19.5),
            radius: const Radius.circular(1.5),
          )
          ..close();
      case OutlineGlyph.heart:
        return Path()
          ..moveTo(12, 20)
          ..cubicTo(12, 20, 5, 15.6, 5, 10)
          ..arcToPoint(const Offset(12, 7.4), radius: const Radius.circular(4))
          ..arcToPoint(const Offset(19, 10), radius: const Radius.circular(4))
          ..cubicTo(19, 15.6, 12, 20, 12, 20)
          ..close();
      case OutlineGlyph.search:
        return _circle(11, 11, 6.5)
          ..addPath(_line(16, 16, 20, 20), Offset.zero);
      case OutlineGlyph.profile:
        return _circle(12, 8.5, 3.5)
          ..moveTo(5, 19.5)
          ..cubicTo(6.2, 16.2, 8.9, 14.5, 12, 14.5)
          ..cubicTo(15.1, 14.5, 17.8, 16.2, 19, 19.5);
      case OutlineGlyph.people:
        return _circle(9, 9, 3.2)
          ..moveTo(3, 19)
          ..cubicTo(3.9, 16, 6.2, 14.6, 9, 14.6)
          ..cubicTo(11.8, 14.6, 14.1, 16, 15, 19)
          ..moveTo(15.2, 6)
          ..cubicTo(17, 6, 18.4, 7.3, 18.4, 9)
          ..cubicTo(18.4, 10.7, 17, 12, 15.2, 12)
          ..moveTo(17, 14.9)
          ..cubicTo(19, 15.4, 20.4, 16.8, 21, 19);
      // Someone reciting: a head and shoulders, and the sound of it.
      case OutlineGlyph.reciter:
        return _circle(9, 9, 3.2)
          ..moveTo(3, 19)
          ..cubicTo(3.9, 16, 6.2, 14.6, 9, 14.6)
          ..cubicTo(11.8, 14.6, 14.1, 16, 15, 19)
          ..moveTo(15.4, 6.6)
          ..quadraticBezierTo(17.2, 9, 15.4, 11.4)
          ..moveTo(18.2, 4.4)
          ..quadraticBezierTo(21.6, 9, 18.2, 13.6);
      case OutlineGlyph.calendar:
        return _calendar();
      case OutlineGlyph.calendarCheck:
        return _calendar()
          ..moveTo(9, 15)
          ..lineTo(11, 17)
          ..lineTo(15, 13);
      case OutlineGlyph.compass:
        return _circle(12, 12, 8.5)
          ..moveTo(15.5, 8.5)
          ..lineTo(13.5, 13.5)
          ..lineTo(8.5, 15.5)
          ..lineTo(10.5, 10.5)
          ..close();
      case OutlineGlyph.grid:
        const r = Radius.circular(1.5);
        return Path()
          ..addRRect(RRect.fromLTRBR(4, 4, 10.5, 10.5, r))
          ..addRRect(RRect.fromLTRBR(13.5, 4, 20, 10.5, r))
          ..addRRect(RRect.fromLTRBR(4, 13.5, 10.5, 20, r))
          ..addRRect(RRect.fromLTRBR(13.5, 13.5, 20, 20, r));
      case OutlineGlyph.share:
        return _line(12, 15, 12, 4)
          ..moveTo(8, 8)
          ..lineTo(12, 4)
          ..lineTo(16, 8)
          ..moveTo(5, 12)
          ..lineTo(5, 18)
          ..arcToPoint(
            const Offset(7, 20),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(17, 20)
          ..arcToPoint(
            const Offset(19, 18),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(19, 12);
      case OutlineGlyph.pin:
        return Path()
          ..moveTo(12, 21)
          ..cubicTo(12, 21, 5.5, 15, 5.5, 10)
          ..arcToPoint(
            const Offset(18.5, 10),
            radius: const Radius.circular(6.5),
          )
          ..cubicTo(18.5, 15, 12, 21, 12, 21)
          ..close()
          ..addPath(_circle(12, 10, 2.3), Offset.zero);
      case OutlineGlyph.chevronDown:
        return Path()
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
      case OutlineGlyph.chevronLeft:
        return Path()
          ..moveTo(15, 5)
          ..lineTo(8, 12)
          ..lineTo(15, 19);
      case OutlineGlyph.chevronRight:
        return Path()
          ..moveTo(9, 6)
          ..lineTo(15, 12)
          ..lineTo(9, 18);
      case OutlineGlyph.playlist:
        return _line(4, 6, 16, 6)
          ..addPath(_line(4, 11, 16, 11), Offset.zero)
          ..addPath(_line(4, 16, 11, 16), Offset.zero)
          ..moveTo(16, 14)
          ..lineTo(16, 20)
          ..lineTo(21, 17)
          ..close();
      case OutlineGlyph.plane:
        return Path()
          ..moveTo(21, 15.5)
          ..lineTo(21, 13.7)
          ..lineTo(13.5, 9)
          ..lineTo(13.5, 4.5)
          ..arcToPoint(
            const Offset(10.5, 4.5),
            radius: const Radius.circular(1.5),
            clockwise: false,
          )
          ..lineTo(10.5, 9)
          ..lineTo(3, 13.7)
          ..lineTo(3, 15.5)
          ..lineTo(10.5, 13.3)
          ..lineTo(10.5, 18)
          ..lineTo(8.5, 19.5)
          ..lineTo(8.5, 21)
          ..lineTo(12, 20)
          ..lineTo(15.5, 21)
          ..lineTo(15.5, 19.5)
          ..lineTo(13.5, 18)
          ..lineTo(13.5, 13.3)
          ..close();
      case OutlineGlyph.stats:
        return _line(5, 20, 5, 11)
          ..addPath(_line(10, 20, 10, 5), Offset.zero)
          ..addPath(_line(15, 20, 15, 13), Offset.zero)
          ..addPath(_line(20, 20, 20, 8), Offset.zero);
      case OutlineGlyph.sliders:
        return _line(4, 7, 14, 7)
          ..addPath(_line(18, 7, 20, 7), Offset.zero)
          ..addPath(_line(4, 17, 8, 17), Offset.zero)
          ..addPath(_line(12, 17, 20, 17), Offset.zero)
          ..addPath(_circle(16, 7, 2), Offset.zero)
          ..addPath(_circle(10, 17, 2), Offset.zero);
      case OutlineGlyph.plus:
        return _line(12, 6, 12, 18)..addPath(_line(6, 12, 18, 12), Offset.zero);
      case OutlineGlyph.minus:
        return _line(6, 12, 18, 12);
      case OutlineGlyph.dragHandle:
        return _line(5, 9, 19, 9)..addPath(_line(5, 15, 19, 15), Offset.zero);
      case OutlineGlyph.check:
        return Path()
          ..moveTo(5, 12.5)
          ..lineTo(9.5, 17)
          ..lineTo(19, 7.5);
      case OutlineGlyph.close:
        return _line(6, 6, 18, 18)..addPath(_line(18, 6, 6, 18), Offset.zero);
      case OutlineGlyph.folder:
        const r = Radius.circular(1.5);
        return Path()
          ..moveTo(4, 7.5)
          ..arcToPoint(const Offset(5.5, 6), radius: r)
          ..lineTo(9.5, 6)
          ..lineTo(11.5, 8)
          ..lineTo(18.5, 8)
          ..arcToPoint(const Offset(20, 9.5), radius: r)
          ..lineTo(20, 17.5)
          ..arcToPoint(const Offset(18.5, 19), radius: r)
          ..lineTo(5.5, 19)
          ..arcToPoint(const Offset(4, 17.5), radius: r)
          ..close();
      case OutlineGlyph.clock:
        return _circle(12, 12, 8.5)
          ..moveTo(12, 7.5)
          ..lineTo(12, 12)
          ..lineTo(15, 14);
      case OutlineGlyph.arrowRight:
        return _line(5, 12, 19, 12)
          ..moveTo(13, 6)
          ..lineTo(19, 12)
          ..lineTo(13, 18);
      case OutlineGlyph.playlistAdd:
        return _line(4, 6, 16, 6)
          ..addPath(_line(4, 11, 16, 11), Offset.zero)
          ..addPath(_line(4, 16, 11, 16), Offset.zero)
          ..addPath(_line(18, 13, 18, 19), Offset.zero)
          ..addPath(_line(15, 16, 21, 16), Offset.zero);
      case OutlineGlyph.speaker:
        return Path()
          ..moveTo(4, 9.5)
          ..lineTo(7.5, 9.5)
          ..lineTo(12, 5.5)
          ..lineTo(12, 18.5)
          ..lineTo(7.5, 14.5)
          ..lineTo(4, 14.5)
          ..close()
          ..moveTo(15.5, 9)
          ..arcToPoint(const Offset(15.5, 15), radius: const Radius.circular(4))
          ..moveTo(18, 6.5)
          ..arcToPoint(
            const Offset(18, 17.5),
            radius: const Radius.circular(7.5),
          );
      case OutlineGlyph.play:
        return Path()
          ..moveTo(8, 5.5)
          ..lineTo(8, 18.5)
          ..lineTo(18, 12)
          ..close();
      case OutlineGlyph.pause:
        return _line(8, 5.5, 8, 18.5)
          ..addPath(_line(16, 5.5, 16, 18.5), Offset.zero);
      case OutlineGlyph.download:
        return _line(12, 4, 12, 15)
          ..moveTo(7.5, 10.5)
          ..lineTo(12, 15)
          ..lineTo(16.5, 10.5)
          ..addPath(_line(5, 19.5, 19, 19.5), Offset.zero);
      case OutlineGlyph.more:
        // Three dots, drawn as round-capped strokes of no length.
        return _line(5.5, 12, 5.51, 12)
          ..addPath(_line(12, 12, 12.01, 12), Offset.zero)
          ..addPath(_line(18.5, 12, 18.51, 12), Offset.zero);
      case OutlineGlyph.trash:
        return _line(5, 7, 19, 7)
          ..moveTo(10, 7)
          ..lineTo(10, 5)
          ..lineTo(14, 5)
          ..lineTo(14, 7)
          ..moveTo(7, 7)
          ..lineTo(8, 20)
          ..lineTo(16, 20)
          ..lineTo(17, 7);
      case OutlineGlyph.repeat:
        return Path()
          ..moveTo(17, 3.5)
          ..lineTo(20, 6.5)
          ..lineTo(17, 9.5)
          ..moveTo(4, 11.5)
          ..lineTo(4, 10.5)
          ..arcToPoint(const Offset(8, 6.5), radius: const Radius.circular(4))
          ..lineTo(20, 6.5)
          ..moveTo(7, 20.5)
          ..lineTo(4, 17.5)
          ..lineTo(7, 14.5)
          ..moveTo(20, 12.5)
          ..lineTo(20, 13.5)
          ..arcToPoint(const Offset(16, 17.5), radius: const Radius.circular(4))
          ..lineTo(4, 17.5);
      case OutlineGlyph.flame:
        return Path()
          ..moveTo(12, 21)
          ..relativeCubicTo(-3.6, 0, -6, -2.5, -6, -5.7)
          ..relativeCubicTo(0, -3.5, 2.6, -5.3, 3.6, -8.6)
          ..relativeCubicTo(0.5, 1.9, 1.6, 3.1, 2.6, 3.5)
          ..relativeCubicTo(0.2, -2.7, 1.6, -5.3, 3.8, -7)
          ..relativeCubicTo(-0.4, 2.7, 0.8, 4.5, 2, 6.1)
          ..relativeCubicTo(0.9, 1.3, 1.6, 2.6, 1.6, 4.4)
          ..relativeCubicTo(0, 4, -2.7, 7.3, -7.6, 7.3)
          ..close();
      case OutlineGlyph.info:
        return _circle(12, 12, 8.5)
          ..addPath(_line(12, 11, 12, 16), Offset.zero)
          ..addPath(_line(12, 8, 12.01, 8), Offset.zero);
      case OutlineGlyph.alert:
        return Path()
          ..moveTo(10.3, 4.9)
          ..arcToPoint(
            const Offset(13.7, 4.9),
            radius: const Radius.circular(2),
          )
          ..lineTo(20.6, 17.1)
          ..arcToPoint(const Offset(18.9, 20), radius: const Radius.circular(2))
          ..lineTo(5.1, 20)
          ..arcToPoint(
            const Offset(3.4, 17.1),
            radius: const Radius.circular(2),
          )
          ..close()
          ..addPath(_line(12, 9.5, 12, 13.5), Offset.zero)
          ..addPath(_line(12, 16.5, 12.01, 16.5), Offset.zero);
      case OutlineGlyph.cloud:
        return _cloud();
      case OutlineGlyph.cloudCheck:
        return _cloud()..addPath(
          Path()
            ..moveTo(9.6, 14.4)
            ..lineTo(11.4, 16.2)
            ..lineTo(14.8, 12.8),
          Offset.zero,
        );
      case OutlineGlyph.logOut:
        return Path()
          ..moveTo(10, 4)
          ..lineTo(5.5, 4)
          ..lineTo(5.5, 20)
          ..lineTo(10, 20)
          ..addPath(_line(10.5, 12, 20, 12), Offset.zero)
          ..addPath(
            Path()
              ..moveTo(16.5, 8.5)
              ..lineTo(20, 12)
              ..lineTo(16.5, 15.5),
            Offset.zero,
          );
      case OutlineGlyph.bookmark:
        return Path()
          ..moveTo(6, 4)
          ..lineTo(18, 4)
          ..lineTo(18, 20)
          ..lineTo(12, 16)
          ..lineTo(6, 20)
          ..close();
      case OutlineGlyph.copy:
        return Path()
          ..addRRect(RRect.fromLTRBR(8, 8, 20, 20, const Radius.circular(2)))
          ..moveTo(16, 8)
          ..lineTo(16, 5)
          ..arcToPoint(
            const Offset(15, 4),
            radius: const Radius.circular(1),
            clockwise: false,
          )
          ..lineTo(5, 4)
          ..arcToPoint(
            const Offset(4, 5),
            radius: const Radius.circular(1),
            clockwise: false,
          )
          ..lineTo(4, 15)
          ..arcToPoint(
            const Offset(5, 16),
            radius: const Radius.circular(1),
            clockwise: false,
          )
          ..lineTo(8, 16);
      case OutlineGlyph.link:
        return Path()
          ..moveTo(10, 14)
          ..arcToPoint(
            const Offset(15.7, 14),
            radius: const Radius.circular(4),
            clockwise: false,
          )
          ..lineTo(18.7, 11)
          ..arcToPoint(
            const Offset(13, 5.3),
            radius: const Radius.circular(4),
            clockwise: false,
          )
          ..lineTo(12, 6.3)
          ..moveTo(14, 10)
          ..arcToPoint(
            const Offset(8.3, 10),
            radius: const Radius.circular(4),
            clockwise: false,
          )
          ..lineTo(5.3, 13)
          ..arcToPoint(
            const Offset(11, 18.7),
            radius: const Radius.circular(4),
            clockwise: false,
          )
          ..lineTo(12, 17.7);
      case OutlineGlyph.bell:
        return Path()
          ..moveTo(6, 16.5)
          ..lineTo(6, 11)
          ..arcToPoint(const Offset(18, 11), radius: const Radius.circular(6))
          ..lineTo(18, 16.5)
          ..lineTo(19.5, 18)
          ..lineTo(4.5, 18)
          ..close()
          ..addPath(_line(10.5, 20.5, 13.5, 20.5), Offset.zero);
      case OutlineGlyph.moon:
        return Path()
          ..moveTo(19, 14.5)
          ..arcToPoint(const Offset(9.5, 5), radius: const Radius.circular(7.5))
          ..arcToPoint(
            const Offset(19, 14.5),
            radius: const Radius.circular(7.5),
            largeArc: true,
            clockwise: false,
          );
      case OutlineGlyph.globe:
        return _circle(12, 12, 8.5)
          ..addPath(_line(3.5, 12, 20.5, 12), Offset.zero)
          ..addOval(
            Rect.fromCenter(center: const Offset(12, 12), width: 8, height: 17),
          );
      case OutlineGlyph.lines:
        return _line(4, 6, 20, 6)
          ..addPath(_line(4, 11, 20, 11), Offset.zero)
          ..addPath(_line(4, 16, 14, 16), Offset.zero);
      case OutlineGlyph.star:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 8.5 : 3.8;
          final a = -math.pi / 2 + i * math.pi / 5;
          final point = Offset(12 + r * math.cos(a), 12.6 + r * math.sin(a));
          i == 0
              ? star.moveTo(point.dx, point.dy)
              : star.lineTo(point.dx, point.dy);
        }
        return star..close();
      case OutlineGlyph.mail:
        return Path()
          ..addRRect(
            RRect.fromLTRBR(3.5, 5.5, 20.5, 18.5, const Radius.circular(2)),
          )
          ..moveTo(4, 7)
          ..lineTo(12, 13)
          ..lineTo(20, 7);
      case OutlineGlyph.code:
        return Path()
          ..moveTo(8.5, 7)
          ..lineTo(3.5, 12)
          ..lineTo(8.5, 17)
          ..moveTo(15.5, 7)
          ..lineTo(20.5, 12)
          ..lineTo(15.5, 17)
          ..addPath(_line(13.5, 5, 10.5, 19), Offset.zero);
      case OutlineGlyph.undo:
        return Path()
          ..moveTo(9, 7)
          ..lineTo(5, 11)
          ..lineTo(9, 15)
          ..moveTo(5, 11)
          ..lineTo(14, 11)
          ..arcToPoint(const Offset(14, 21), radius: const Radius.circular(5))
          ..lineTo(12, 21);
      case OutlineGlyph.reset:
        // "M5 12a7 7 0 1 0 2.1-5" and "M5 4v4h4", as in the mockups.
        return Path()
          ..moveTo(5, 12)
          ..arcToPoint(
            const Offset(7.1, 7),
            radius: const Radius.circular(7),
            largeArc: true,
            clockwise: false,
          )
          ..moveTo(5, 4)
          ..lineTo(5, 8)
          ..lineTo(9, 8);
      case OutlineGlyph.alarm:
        return _circle(12, 13, 7)
          ..moveTo(12, 9.5)
          ..lineTo(12, 13)
          ..lineTo(14.5, 14.5)
          ..addPath(_line(4, 6.5, 6.5, 4), Offset.zero)
          ..addPath(_line(20, 6.5, 17.5, 4), Offset.zero);
      case OutlineGlyph.eye:
        return Path()
          ..moveTo(3, 12)
          ..quadraticBezierTo(12, 3.5, 21, 12)
          ..quadraticBezierTo(12, 20.5, 3, 12)
          ..close()
          ..addPath(_circle(12, 12, 2.8), Offset.zero);
      // A screen on its stand, with play on it.
      case OutlineGlyph.slideshow:
        return Path()
          ..addRRect(
            RRect.fromLTRBR(3, 4.5, 21, 16.5, const Radius.circular(2.5)),
          )
          ..addPath(_line(8.5, 20, 15.5, 20), Offset.zero)
          ..moveTo(10.3, 7.9)
          ..lineTo(10.3, 13.1)
          ..lineTo(14.6, 10.5)
          ..close();
      case OutlineGlyph.autoScroll:
        // Lines of text with an arrow running down beside them.
        return _line(4, 5.5, 12, 5.5)
          ..addPath(_line(4, 12, 12, 12), Offset.zero)
          ..addPath(_line(4, 18.5, 12, 18.5), Offset.zero)
          ..addPath(_line(18, 4.5, 18, 19), Offset.zero)
          ..moveTo(14.8, 15.8)
          ..lineTo(18, 19)
          ..lineTo(21.2, 15.8);
      case OutlineGlyph.expand:
        return Path()
          ..moveTo(4.5, 9)
          ..lineTo(4.5, 4.5)
          ..lineTo(9, 4.5)
          ..moveTo(15, 4.5)
          ..lineTo(19.5, 4.5)
          ..lineTo(19.5, 9)
          ..moveTo(19.5, 15)
          ..lineTo(19.5, 19.5)
          ..lineTo(15, 19.5)
          ..moveTo(9, 19.5)
          ..lineTo(4.5, 19.5)
          ..lineTo(4.5, 15);
      case OutlineGlyph.collapse:
        return Path()
          ..moveTo(9, 4.5)
          ..lineTo(9, 9)
          ..lineTo(4.5, 9)
          ..moveTo(19.5, 9)
          ..lineTo(15, 9)
          ..lineTo(15, 4.5)
          ..moveTo(15, 19.5)
          ..lineTo(15, 15)
          ..lineTo(19.5, 15)
          ..moveTo(4.5, 15)
          ..lineTo(9, 15)
          ..lineTo(9, 19.5);
      case OutlineGlyph.checklist:
        // Two ticked lines and one still open.
        return Path()
          ..moveTo(3.5, 6)
          ..lineTo(5.2, 7.7)
          ..lineTo(8.3, 4.4)
          ..moveTo(3.5, 12.5)
          ..lineTo(5.2, 14.2)
          ..lineTo(8.3, 10.9)
          ..addPath(_circle(5.8, 19, 1.7), Offset.zero)
          ..addPath(_line(12, 6, 20.5, 6), Offset.zero)
          ..addPath(_line(12, 12.5, 20.5, 12.5), Offset.zero)
          ..addPath(_line(12, 19, 20.5, 19), Offset.zero);
      case OutlineGlyph.pencil:
        return Path()
          ..moveTo(4, 20)
          ..lineTo(4.8, 16)
          ..lineTo(15.5, 5.3)
          ..arcToPoint(
            const Offset(18.7, 8.5),
            radius: const Radius.circular(2.3),
          )
          ..lineTo(8, 19.2)
          ..close()
          ..addPath(_line(13.5, 7.3, 16.7, 10.5), Offset.zero);
      case OutlineGlyph.history:
        return Path()
          ..moveTo(4, 12)
          ..arcToPoint(
            const Offset(6.3, 6.4),
            radius: const Radius.circular(8),
            largeArc: true,
            clockwise: false,
          )
          ..addPath(
            Path()
              ..moveTo(4, 4)
              ..lineTo(4, 8)
              ..lineTo(8, 8),
            Offset.zero,
          )
          ..addPath(
            Path()
              ..moveTo(12, 8)
              ..lineTo(12, 12)
              ..lineTo(15, 14),
            Offset.zero,
          );
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.filled != filled;
}
