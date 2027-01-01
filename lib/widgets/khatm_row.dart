import '../utils/quran_percent.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/recitation_tracker_state.dart';
import '../pages/quran/quran_page.dart' show khatmsByRecency;
import '../pages/quran/recitation_track_sheet.dart';
import '../services/recitation_tracker_manager.dart';
import '../theme/shia_colors.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';

/// The reader's Khatm among their aamaal: where the one read last has got
/// to, and a tap to carry it on. Without one, the way to start it.
class KhatmRow extends StatefulWidget {
  const KhatmRow({super.key, this.first = false, this.last = false});

  final bool first;
  final bool last;

  @override
  State<KhatmRow> createState() => _KhatmRowState();
}

class _KhatmRowState extends State<KhatmRow> {
  @override
  void initState() {
    super.initState();
    unawaited(RecitationTrackerManager.instance.loadRecitations());
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: RecitationTrackerManager.instance,
      builder: (context, _) {
        final state = RecitationTrackerManager.instance.state;
        final khatm = khatmsByRecency(state).firstOrNull;
        return CardListRow(
          first: widget.first,
          last: widget.last,
          leading: OutlineIcon(
            OutlineGlyph.bookmark,
            size: 22,
            color: colors.accent,
          ),
          title: Text(
            khatm == null
                ? l10n.quranStartKhatm
                : l10n.readerKhatmFor(recitationTrackName(khatm, l10n)),
          ),
          subtitle: Text(
            khatm == null
                ? l10n.quranStartKhatmHint
                : _progress(state, khatm, l10n),
          ),
          trailing: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
            child: OutlineIcon(
              OutlineGlyph.chevronRight,
              size: 16,
              color: colors.chevron,
              strokeWidth: 2.4,
            ),
          ),
          onTap: () => unawaited(
            khatm == null
                ? showRecitationTrackSheet(context)
                : openRecitationTrack(context, khatm),
          ),
        );
      },
    );
  }

  static String _progress(
    RecitationTrackerState state,
    String khatm,
    AppLocalizations l10n,
  ) {
    final target = state.resumeTargetFor(khatm);
    final percent = state.percentCompleteFor(khatm);
    return [
      describeRecitationPosition(
        target.verse,
        byJuz: target.inJuz,
        compact: true,
      ),
      if (percent > 0)
        l10n.quranPercentRead(
          localizeDigits(quranPercentDigits(percent), l10n),
        ),
    ].join(' · ');
  }
}
