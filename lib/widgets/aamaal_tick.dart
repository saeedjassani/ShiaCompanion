import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/shia_colors.dart';
import 'outline_icon.dart';

/// The circle of a checklist line: empty until it is done, then filled with
/// a tick. One done several times over ([goal]) fills round as it is counted,
/// with the [count] inside. Only the drawing: whoever shows it handles the tap and says what
/// it is.
class AamaalTick extends StatelessWidget {
  const AamaalTick({
    super.key,
    required this.done,
    this.count = 0,
    this.goal = 1,
    this.size = 28,
  });

  final bool done;
  final int count;
  final int goal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    if (!done && count > 0) {
      return CustomPaint(
        painter: _RingPainter(
          progress: count / goal,
          track: colors.chevron,
          color: colors.accent,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: FittedBox(
              child: Text(
                localizeDigits('$count', context.l10n),
                style: ShiaText.secondary.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.accent,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return AnimatedContainer(
      duration: duration,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? colors.accent : colors.accent.withValues(alpha: 0),
        border: Border.all(
          width: 2,
          color: done ? colors.accent : colors.chevron,
        ),
      ),
      child: AnimatedScale(
        scale: done ? 1 : 0.4,
        duration: duration,
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: done ? 1 : 0,
          duration: duration,
          child: Center(
            child: OutlineIcon(
              OutlineGlyph.check,
              size: size * 0.62,
              color: colors.onAccent,
              strokeWidth: 3,
            ),
          ),
        ),
      ),
    );
  }
}

/// A day of the checklist as its date in a ring that fills as the day's
/// list does. A day that was not finished is only less full, never marked as
/// missed.
class AamaalDayRing extends StatelessWidget {
  const AamaalDayRing({
    super.key,
    required this.day,
    required this.progress,
    this.size = 40,
  });

  final int day;

  /// 0 to 1.
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final full = progress >= 1;
    return CustomPaint(
      painter: _RingPainter(
        progress: progress,
        track: colors.line,
        color: colors.accent,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              localizeDigits('$day', context.l10n),
              style: ShiaText.secondary.copyWith(
                fontWeight: FontWeight.w600,
                color: full ? colors.onAccent : colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
  });

  final double progress;
  final Color track;
  final Color color;

  static const double _stroke = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (progress >= 1) {
      canvas.drawCircle(center, radius, Paint()..color = color);
      return;
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: center, radius: radius - _stroke / 2);
    canvas.drawOval(rect, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.color != color;
}
