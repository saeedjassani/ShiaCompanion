import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/page_chrome.dart';

/// The ⋯ of an aamaal card on Home: off it for today, or for good, with Undo
/// either way. Both callbacks return what undoes them.
class HideFromHomeButton extends StatelessWidget {
  const HideFromHomeButton({
    super.key,
    required this.cardTitle,
    required this.onHideForToday,
    required this.onHide,
  });

  final String cardTitle;
  final Future<VoidCallback> Function() onHideForToday;
  final Future<VoidCallback> Function() onHide;

  Future<void> _open(BuildContext anchor) async {
    final l10n = anchor.l10n;
    final forToday = await showMenuAt<bool>(anchor, [
      PopupMenuItem(value: true, child: Text(l10n.aamaalHideForToday)),
      PopupMenuItem(value: false, child: Text(l10n.aamaalHideFromHome)),
    ]);
    if (forToday == null) return;
    final undo = await (forToday ? onHideForToday() : onHide());
    showToast(
      forToday ? l10n.aamaalHiddenForToday : l10n.aamaalHiddenFromHome,
      actionLabel: l10n.commonUndo,
      onAction: undo,
    );
  }

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => MoreButton(
      label: '${anchor.l10n.trackMoreOptions}, $cardTitle',
      onPressed: () => unawaited(_open(anchor)),
    ),
  );
}
