import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../services/admin_access_service.dart';
import '../../services/analytics_service.dart';
import '../../widgets/responsive_content.dart';

/// The super admin's list of everyone with admin access, where they add an
/// admin (searching accounts by name or email) and remove one - see
/// [AdminAccessService]. The list is rebuilt from the accounts' claims each
/// time the page opens, so admins made elsewhere show up. English only, like
/// the other admin tools.
class ManageAdminsPage extends StatefulWidget {
  const ManageAdminsPage({super.key});

  @override
  State<ManageAdminsPage> createState() => _ManageAdminsPageState();
}

class _ManageAdminsPageState extends State<ManageAdminsPage> {
  late final Stream<List<AdminAccount>> _admins;

  /// While a request is out: the uid it is about ([_adding] or [_syncing]
  /// otherwise), so only that control shows it is busy and nothing else can
  /// be sent meanwhile - a sync that overlapped a grant could drop the new
  /// admin from the list.
  String? _busy;

  static const String _adding = '';
  static const String _syncing = '<sync>';

  static final DateFormat _dateFormat = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    trackScreen('Manage Admins Page');
    _admins = AdminAccessService.watchAdmins();
    // Pick up admins made with setAdmin.js or by an older build, so the list
    // is never missing someone. Quiet unless it fails.
    if (AdminAccessService.canSubmit) {
      unawaited(_run(_syncing, null, AdminAccessService.sync, quiet: true));
    }
  }

  Future<void> _run(
    String busyKey,
    String? analyticsId,
    Future<AdminRequestOutcome> Function() request, {
    bool quiet = false,
  }) async {
    setState(() => _busy = busyKey);
    if (analyticsId != null) {
      // GA4 only: an admin's housekeeping is not a reader's choice.
      unawaited(AnalyticsService.feature(analyticsId, countOnDashboard: false));
    }
    final outcome = await request();
    if (!mounted) return;
    setState(() => _busy = null);
    if (quiet && outcome.succeeded) return;
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outcome.message,
          style: outcome.succeeded
              ? null
              : TextStyle(color: colorScheme.onErrorContainer),
        ),
        backgroundColor: outcome.succeeded ? null : colorScheme.errorContainer,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  Future<void> _addAdmin() async {
    final email = await showDialog<String>(
      context: context,
      builder: (context) => const _AddAdminDialog(),
    );
    if (email == null || !mounted) return;
    await _run(_adding, 'admin_granted', () => AdminAccessService.grant(email));
  }

  Future<void> _removeAdmin(AdminAccount account) async {
    final who = account.email.isNotEmpty ? account.email : account.uid;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove admin?'),
        content: Text(
          '$who will lose access to the admin tools. Their access ends '
          'within an hour.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      account.uid,
      'admin_revoked',
      () => AdminAccessService.revoke(account.uid),
    );
  }

  Future<void> _sync() =>
      _run(_syncing, 'admins_synced', AdminAccessService.sync);

  @override
  Widget build(BuildContext context) {
    final busy = _busy != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Admins'),
        actions: [
          if (_busy == _syncing)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: 'Find existing admins',
              icon: const Icon(Icons.sync_rounded),
              onPressed: busy ? null : _sync,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: busy ? null : _addAdmin,
        icon: _busy == _adding
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add admin'),
      ),
      body: StreamBuilder<List<AdminAccount>>(
        stream: _admins,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _Message(
              'Could not load admins: ${snapshot.error}\n\n'
              'Only a super admin can open this list. If you just became one, '
              'reopen the app.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final admins = snapshot.data!;
          if (admins.isEmpty) {
            return _Message(
              'No admins listed yet. Tap the sync button above to find '
              'everyone who already has admin access.',
              action: busy
                  ? null
                  : TextButton.icon(
                      onPressed: _sync,
                      icon: const Icon(Icons.sync_rounded),
                      label: const Text('Find existing admins'),
                    ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              for (final account in admins)
                ResponsiveContent(
                  maxWidth: listContentWidth,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: _AdminCard(
                    account: account,
                    isYou: account.uid == user?.uid,
                    dateFormat: _dateFormat,
                    busy: _busy == account.uid,
                    onRemove: busy ? null : () => _removeAdmin(account),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.account,
    required this.isYou,
    required this.dateFormat,
    required this.busy,
    required this.onRemove,
  });

  final AdminAccount account;
  final bool isYou;
  final DateFormat dateFormat;
  final bool busy;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final title = account.displayName.isNotEmpty
        ? account.displayName
        : account.email.isNotEmpty
        ? account.email
        : account.uid;
    final details = [
      if (account.displayName.isNotEmpty && account.email.isNotEmpty)
        account.email,
      if (account.grantedBy.isNotEmpty)
        'Added by ${account.grantedBy}'
            '${account.grantedAt != null ? ' on ${dateFormat.format(account.grantedAt!)}' : ''}',
    ];
    // Super admins are changed with setAdmin.js only, and no one removes
    // themselves, so neither gets a remove button.
    final removable = !account.isSuperAdmin && !isYou;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(
          account.isSuperAdmin
              ? Icons.admin_panel_settings_rounded
              : Icons.shield_outlined,
          color: colorScheme.primary,
        ),
        title: Row(
          children: [
            Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
            for (final badge in [
              if (account.isSuperAdmin) 'Super admin',
              if (isYou) 'You',
            ]) ...[const SizedBox(width: 6), _Badge(badge)],
          ],
        ),
        subtitle: details.isEmpty ? null : Text(details.join('\n')),
        isThreeLine: details.length > 1,
        trailing: !removable
            ? null
            : busy
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                tooltip: 'Remove admin',
                icon: const Icon(Icons.person_remove_outlined),
                color: colorScheme.error,
                onPressed: onRemove,
              ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colorScheme.onSecondaryContainer),
      ),
    );
  }
}

/// Finds the account to make an admin: type part of a name or email and pick
/// from what [AdminAccessService.search] finds, or type a whole email and
/// press Add. Pops the chosen email.
class _AddAdminDialog extends StatefulWidget {
  const _AddAdminDialog();

  @override
  State<_AddAdminDialog> createState() => _AddAdminDialogState();
}

class _AddAdminDialogState extends State<_AddAdminDialog> {
  final TextEditingController _query = TextEditingController();
  Timer? _debounce;

  /// Bumped on every edit, so the answer to a search the reader has since
  /// typed past is dropped rather than shown.
  int _generation = 0;
  bool _searching = false;
  AdminSearchOutcome? _outcome;
  String? _error;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get _typedEmail => _emailPattern.hasMatch(_query.text.trim());

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();
    final generation = ++_generation;
    if (query.length < AdminAccessService.minSearchLength) {
      setState(() {
        _searching = false;
        _outcome = null;
        _error = null;
      });
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    // Each search is a request the Cloud Function answers by walking every
    // account, so wait for a pause in typing rather than send one per key.
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final outcome = await AdminAccessService.search(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _searching = false;
        _outcome = outcome;
      });
    });
  }

  void _submitTyped() {
    if (!_typedEmail) {
      setState(() => _error = 'Pick someone below, or type their whole email.');
      return;
    }
    Navigator.pop(context, _query.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final outcome = _outcome;
    return AlertDialog(
      title: const Text('Add admin'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Search by name or email. They must have signed in to the app '
              'once.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _query,
              autofocus: true,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (_) {
                if (_typedEmail) _submitTyped();
              },
              decoration: InputDecoration(
                labelText: 'Name or email',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            if (outcome != null) ...[
              const SizedBox(height: 8),
              Text(
                outcome.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: outcome.succeeded
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.error,
                ),
              ),
              if (outcome.matches.isNotEmpty)
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final match in outcome.matches)
                        _MatchTile(
                          match: match,
                          onPick: () => Navigator.pop(context, match.email),
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (_typedEmail)
          FilledButton(onPressed: _submitTyped, child: const Text('Add')),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match, required this.onPick});

  final UserMatch match;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final hasName = match.displayName.isNotEmpty;
    // An account with no email can't be granted by email; none should
    // exist (sign-in is Google, Apple or email), but don't offer one.
    final pickable = !match.isAdmin && match.email.isNotEmpty;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: pickable,
      leading: Icon(
        match.isAdmin ? Icons.shield_outlined : Icons.person_outline_rounded,
      ),
      title: Text(
        hasName ? match.displayName : match.email,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: hasName && match.email.isNotEmpty
          ? Text(match.email, overflow: TextOverflow.ellipsis)
          : null,
      trailing: match.isAdmin ? const _Badge('Admin') : null,
      onTap: pickable ? onPick : null,
    );
  }
}
