// User management (profile menu): who in the company can use Digital
// Assistant, with their role. Invite people, change roles, resend an invite,
// remove someone. Your own row can't be changed, so there's always an admin.
// HTML: #users in the click dummy.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../data/company_users.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';
import '../widgets/da_shell.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final result = await showDaDialog<(List<String>, UserRole)>(context, (_) => const _InviteDialog());
    if (result == null || !mounted) return;
    final (emails, role) = result;
    setState(() => companyUsers.addAll([for (final e in emails) CompanyUser(email: e, role: role, invited: true)]));
    showDaToast(context, emails.length == 1 ? 'Invite sent to ${emails.single}' : '${emails.length} invites sent');
  }

  Future<void> _remove(CompanyUser u) async {
    final ok = await confirmDestructive(
      context,
      title: 'Remove ${u.displayName}?',
      body: u.invited
          ? 'The invite stops working.'
          : 'They lose access to Digital Assistant right away. Meetings they attended keep their transcripts and recaps.',
      confirmLabel: u.invited ? 'Cancel invite' : 'Remove',
    );
    if (!ok || !mounted) return;
    setState(() => companyUsers.remove(u));
    showDaToast(context, u.invited ? 'Invite for ${u.email} cancelled' : '${u.displayName} removed');
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final q = _query.text.trim().toLowerCase();
    final shown = [for (final u in companyUsers) if (q.isEmpty || u.displayName.toLowerCase().contains(q) || u.email.contains(q)) u];
    final admins = companyUsers.where((u) => u.role == UserRole.admin).length;
    return DaShell(
      body: DaPage(maxWidth: 960, children: [
        DaPageHeader(
          title: 'User management',
          caption: 'Who in your company can use Digital Assistant',
          actions: [FButton(mainAxisSize: .min, onPress: _invite, prefix: const Icon(FLucideIcons.userPlus), child: const Text('Invite people'))],
        ),
        const SizedBox(height: DaSpace.s6),
        DaCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            DaHeading('People', caption: '${companyUsers.length} of $companySeats seats used · $admins ${admins == 1 ? 'admin' : 'admins'}'),
            const SizedBox(height: DaSpace.s4),
            FTextField(
              control: .managed(controller: _query, onChange: (_) => setState(() {})),
              hint: 'Search by name or email',
              prefixBuilder: (context, style, variants) => const Padding(padding: EdgeInsets.only(left: DaSpace.s3), child: Icon(FLucideIcons.search, size: 18)),
            ),
            const SizedBox(height: DaSpace.s3),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: DaSpace.s6),
                child: Text('No one matches “${_query.text.trim()}”.', textAlign: TextAlign.center, style: DaType.caption.copyWith(color: c.textMuted)),
              ),
            for (final u in shown)
              _UserRow(
                key: ValueKey(u.email),
                user: u,
                onRole: (r) {
                  setState(() => u.role = r);
                  showDaToast(context, '${u.displayName} is now ${r == UserRole.admin ? 'an admin' : 'a member'}');
                },
                onResend: () => showDaToast(context, 'Invite sent again to ${u.email}'),
                onRemove: () => _remove(u),
              ),
            const SizedBox(height: DaSpace.s4),
            Text(
              'Admin: ${UserRole.admin.description} Member: ${UserRole.member.description}',
              style: DaType.caption.copyWith(color: c.textMuted),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({super.key, required this.user, required this.onRole, required this.onResend, required this.onRemove});
  final CompanyUser user;
  final ValueChanged<UserRole> onRole;
  final VoidCallback onResend;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final u = user;
    final who = Row(children: [
      DaInitials(u.initials),
      const SizedBox(width: DaSpace.s3),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: DaSpace.s2, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(u.displayName, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
            if (u.you) const DaChip('You', tone: DaChipTone.muted),
            if (u.invited) const DaChip('Invited', tone: DaChipTone.muted, icon: FLucideIcons.mail),
          ]),
          Text(
            u.invited ? '${u.email} · hasn’t signed in yet' : '${u.email} · active ${u.lastActive!.toLowerCase()}',
            overflow: TextOverflow.ellipsis,
            style: DaType.caption.copyWith(color: c.textMuted),
          ),
        ]),
      ),
    ]);
    final role = u.you
        // Your own role is fixed: there's always at least one admin.
        ? FTooltip(tipBuilder: (_, _) => const Text('You can’t change your own role'), child: DaChip(u.role.label, tone: DaChipTone.neutral))
        : Semantics(
            label: 'Role of ${u.displayName}',
            child: SizedBox(
              width: 140,
              child: FSelect<UserRole>(
                items: {for (final r in UserRole.values) r.label: r},
                control: .managed(initial: u.role, onChange: (r) => r == null || r == u.role ? null : onRole(r)),
              ),
            ),
          );
    final more = u.you
        ? const SizedBox(width: 36)
        : DaMoreMenu(
            tooltip: 'Actions for ${u.displayName}',
            groups: [
              if (u.invited) [(icon: FLucideIcons.mail, label: 'Resend invite', onPress: onResend, destructive: false)],
              [(icon: FLucideIcons.trash2, label: u.invited ? 'Cancel invite' : 'Remove from company', onPress: onRemove, destructive: true)],
            ],
          );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 560
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                who,
                const SizedBox(height: DaSpace.s2),
                Row(children: [const SizedBox(width: 32 + DaSpace.s3), role, const Spacer(), more]),
              ])
            : Row(children: [Expanded(child: who), const SizedBox(width: DaSpace.s3), role, const SizedBox(width: DaSpace.s2), more]),
      ),
    );
  }
}

/// Invite people: several emails at once and the role they get.
class _InviteDialog extends StatefulWidget {
  const _InviteDialog();
  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _emails = TextEditingController();
  var _role = UserRole.member;
  String? _error;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emails.dispose();
    super.dispose();
  }

  List<String> get _parsed => {
        for (final e in _emails.text.split(RegExp(r'[,;\s]+'))) if (e.trim().isNotEmpty) e.trim().toLowerCase(),
      }.toList();

  void _send() {
    final emails = _parsed;
    final bad = emails.where((e) => !_email.hasMatch(e)).toList();
    final taken = emails.where((e) => companyUsers.any((u) => u.email == e)).toList();
    setState(() {
      _error = emails.isEmpty
          ? 'Enter at least one email address.'
          : bad.isNotEmpty
              ? '“${bad.first}” isn’t an email address.'
              : taken.isNotEmpty
                  ? '${taken.first} already has access or an invite.'
                  : companyUsers.length + emails.length > companySeats
                      ? 'Only ${companySeats - companyUsers.length} seats left in your plan.'
                      : null;
    });
    if (_error == null) Navigator.of(context).pop((emails, _role));
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final n = _parsed.length;
    return DaDialog(
      title: 'Invite people',
      subtitle: 'They get an email with a link to sign in with their work account.',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        DaField(
          label: 'Email addresses',
          controller: _emails,
          hint: 'name@company.com',
          helper: 'Several at once: separate them with commas or new lines.',
          errorText: _error,
          minLines: 2,
          maxLines: 4,
          autofocus: true,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: DaSpace.s4),
        Text('Role', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
        const SizedBox(height: DaSpace.s2),
        DaSegmented<UserRole>(
          options: [for (final r in UserRole.values.reversed) (r, r.label, null)],
          value: _role,
          onChanged: (r) => setState(() => _role = r),
        ),
        const SizedBox(height: DaSpace.s2),
        Text(_role.description, style: DaType.caption.copyWith(color: c.textMuted)),
      ]),
      actions: [
        FButton(variant: .ghost, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FButton(mainAxisSize: .min, onPress: _send, child: Text(n > 1 ? 'Send $n invites' : 'Send invite')),
      ],
    );
  }
}
