import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/quran_circle_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/quran_index.dart';
import '../../widgets/audio_download_button.dart' show PlayerIconButton;
import '../../widgets/outline_icon.dart';
import '../../widgets/reader_top_bar.dart';
import 'quran_circle_page.dart' show changeQuranCircle;

/// "Al-Baqarah 255", as the app language writes it.
String quranVerseLabel(VerseKey verse, AppLocalizations l10n) =>
    l10n.quranSurahAyah(
      surahInfoFor(verse.surah)?.displayName ??
          l10n.quranSurahNumber(verse.surah),
      verse.ayah ?? 1,
    );

/// What a circle is doing, in a few words: "Ahmed is reciting".
String quranCircleStatusLabel(
  QuranCircleSession session,
  AppLocalizations l10n,
) {
  final name = session.circle?.reciterName ?? '';
  return switch (session.status) {
    QuranCircleStatus.offline => l10n.quranCircleOffline,
    QuranCircleStatus.paused => l10n.quranCirclePaused,
    QuranCircleStatus.reciterAway =>
      name.isEmpty ? l10n.quranCircleAwayNoName : l10n.quranCircleAway(name),
    QuranCircleStatus.live when session.isMyTurn => l10n.quranCircleYourTurn,
    QuranCircleStatus.live =>
      name.isEmpty
          ? l10n.quranCircleRecitingNoName
          : l10n.quranCircleReciting(name),
  };
}

/// What the reader's capsule holds in a Quran circle, in place of its tools:
/// who is reciting and where, the text settings and the people - and for
/// whoever's turn it is, the way on to the next verse, under the thumb.
class QuranCircleBar extends StatelessWidget {
  const QuranCircleBar({
    super.key,
    required this.session,
    required this.onText,
    required this.onPeople,
    required this.onPlace,
    required this.onStep,
  });

  final QuranCircleSession session;
  final VoidCallback onText;
  final VoidCallback onPeople;
  final VoidCallback onPlace;
  final void Function({required bool forward}) onStep;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final colors = ShiaColors.of(context);
        final l10n = context.l10n;
        final setsVerse = session.setsVerse;
        final canStart = session.isMyTurn && !setsVerse;
        return Row(
          children: [
            if (setsVerse)
              PlayerIconButton(
                label: l10n.quranCirclePrevious,
                icon: OutlineIcon(
                  OutlineGlyph.chevronLeft,
                  size: 20,
                  color: colors.accent,
                  strokeWidth: 2.2,
                ),
                onPressed: () => onStep(forward: false),
              )
            else
              const SizedBox(width: 12),
            Expanded(
              child: _Place(session: session, onTap: onPlace),
            ),
            PlayerIconButton(
              label: l10n.actionText,
              icon: Text(
                l10n.textSizeGlyph,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: colors.accent,
                ),
              ),
              onPressed: onText,
            ),
            _PeopleButton(count: session.count, onPressed: onPeople),
            if (setsVerse || canStart) ...[
              const SizedBox(width: 2),
              _MainButton(
                label: setsVerse ? l10n.quranCircleNext : l10n.quranCircleBegin,
                glyph: setsVerse ? OutlineGlyph.arrowRight : OutlineGlyph.play,
                onPressed: setsVerse
                    ? () => onStep(forward: true)
                    : () => unawaited(
                        changeQuranCircle(
                          l10n,
                          () => session.setReciting(true),
                        ),
                      ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// "Pass the turn", at the end of the reader's top bar for whoever has it:
/// in words, and away from the thumb that goes on to the next verse.
class QuranCirclePassButton extends StatelessWidget {
  const QuranCirclePassButton({
    super.key,
    required this.session,
    required this.onPressed,
  });

  final QuranCircleSession session;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        if (!session.isMyTurn) return const SizedBox(width: 44);
        final colors = ShiaColors.of(context);
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.min(MediaQuery.sizeOf(context).width * 0.38, 220),
          ),
          child: Semantics(
            button: true,
            child: Material(
              color: colors.tintedNotice,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  // As wide as its words, and no wider.
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      context.l10n.quranCircleGiveTurn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // The top bar is a fixed height.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: ReaderTopBar.maxTextScale),
                      style: ShiaText.secondary.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.session, required this.onTap});

  final QuranCircleSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final verse = session.place?.verse;
    final isLive = session.status == QuranCircleStatus.live;
    // The capsule is a fixed height, however large the system text is.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final hint = session.setsVerse
        ? l10n.quranCircleGoTo
        : l10n.quranCircleReturn;
    return Semantics(
      button: true,
      hint: hint,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (verse != null)
                Text(
                  quranVerseLabel(verse, l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: scaler,
                  style: ShiaText.caption.copyWith(
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              Row(
                children: [
                  if (isLive) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 6),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Expanded(
                    child: Text(
                      quranCircleStatusLabel(session, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: scaler,
                      style: ShiaText.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeopleButton extends StatelessWidget {
  const _PeopleButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return PlayerIconButton(
      label: '${l10n.quranCirclePeople}, ${l10n.quranCircleHere(count)}',
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlineIcon(OutlineGlyph.people, size: 20, color: colors.accent),
          Text(
            localizeDigits('$count', l10n),
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 11,
              height: 1.1,
              fontWeight: FontWeight.w600,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
      onPressed: onPressed,
    );
  }
}

/// The capsule's one filled button.
class _MainButton extends StatelessWidget {
  const _MainButton({
    required this.label,
    required this.glyph,
    required this.onPressed,
  });

  final String label;
  final OutlineGlyph glyph;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Material(
          color: colors.accent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 62,
              height: 50,
              child: Center(
                child: OutlineIcon(
                  glyph,
                  size: 24,
                  color: colors.onAccent,
                  strokeWidth: 2.2,
                  filled: glyph == OutlineGlyph.play,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
