import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../services/admin_access_service.dart';
import '../../services/analytics_service.dart';
import '../../widgets/responsive_content.dart';

/// The super admin's list of everyone with admin access, where they add an
/// admin by email and remove one - see [AdminAccessService]. English only,
/// like the other admin tools.
class ManageAdminsPage extends StatefulWidget {
  const ManageAdminsPage({super.key});

  @override
  State<ManageAdminsPage> createState() => _ManageAdminsPageState();
}

class _ManageAdminsPageState extends State<ManageAdminsPage> {
  late final Stream<List<AdminAccount>> _admins;

  /// While a request is out: the uid it is about ('' for add and sync), so
  /// only that row shows it is busy and nothing else can be sent meanwhile.
  String? _busy;

  static final DateFormat _dateFormat = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    trackScreen('Manage Admins Page');
    _admins = AdminAccessService.watchAdmins();
  }

  Future<void> _run(
    String busyKey,
    String analyticsId,
    Future<AdminRequestOutcome> Function() request,
  ) async {
    setState(() => _busy = busyKey);
    // GA4 only: an admin's housekeeping is not a reader's choice.
    unawaited(AnalyticsService.feature(analyticsId, countOnDashboard: false));
    final outcome = await request();
    if (!mounted) return;
    setState(() => _busy = null);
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
    await _run('', 'admin_granted', () => AdminAccessService.grant(email));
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

  Future<void> _sync() => _run('', 'admins_synced', AdminAccessService.sync);

  @override
  Widget build(BuildContext context) {
    final busy = _busy != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Admins'),
        actions: [
          IconButton(
            tooltip: 'Find existing admins',
            icon: const Icon(Icons.sync_rounded),
            onPressed: busy ? null : _sync,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: busy ? null : _addAdmin,
        icon: _busy == ''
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

class _AddAdminDialog extends StatefulWidget {
  const _AddAdminDialog();

  @override
  State<_AddAdminDialog> createState() => _AddAdminDialogState();
}

class _AddAdminDialogState extends State<_AddAdminDialog> {
  final TextEditingController _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Enter an email address.');
      return;
    }
    Navigator.pop(context, email);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add admin'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'The email they sign in to the app with. They must have signed '
            'in once.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Email',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
