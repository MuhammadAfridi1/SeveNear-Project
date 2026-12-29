import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../providers/admin_provider.dart';

/// Which accounts an [AccountListPage] shows.
enum AccountListMode { providers, users }

/// Searchable account directory with status filters.
///
/// Pending providers can be approved; active accounts can be suspended and
/// suspended ones reactivated.
class AccountListPage extends StatefulWidget {
  const AccountListPage({super.key, required this.mode});

  final AccountListMode mode;

  @override
  State<AccountListPage> createState() => _AccountListPageState();
}

class _AccountListPageState extends State<AccountListPage> {
  final _search = TextEditingController();

  /// `null` means "All".
  AccountStatus? _status;

  bool get _isProviders => widget.mode == AccountListMode.providers;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final source = _isProviders ? admin.providers : admin.users;

    // Pending first (they need action), then alphabetical.
    final items = AdminProvider.search(source, _search.text)
        .where((u) => _status == null || u.status == _status)
        .toList()
      ..sort((a, b) {
        final aPending = a.status == AccountStatus.pending ? 0 : 1;
        final bPending = b.status == AccountStatus.pending ? 0 : 1;
        return aPending != bPending
            ? aPending - bPending
            : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    final filters = <(String, AccountStatus?)>[
      ('All', null),
      ('Active', AccountStatus.active),
      if (_isProviders) ('Pending', AccountStatus.pending),
      ('Suspended', AccountStatus.suspended),
    ];
    int countFor(AccountStatus? s) =>
        source.where((u) => s == null || u.status == s).length;

    return AppPage(
      title: _isProviders ? 'Providers' : 'Accounts',
      subtitle: _isProviders
          ? 'Review and verify professionals.'
          : 'Everyone registered on ServeNear.',
      children: [
        SearchField(
          controller: _search,
          hint: _isProviders ? 'Search providers' : 'Search name, email or city',
          onChanged: (_) => setState(() {}),
          onClear: () => setState(_search.clear),
        ),
        const Gap(Space.sm),
        EdgeToEdge(
          builder: (context, padding) => ChoiceChipBar(
            padding: padding,
            options: [
              for (final (label, status) in filters)
                ChipOption(label, count: countFor(status)),
            ],
            selectedIndex: filters.indexWhere((f) => f.$2 == _status),
            onSelected: (i) => setState(() => _status = filters[i].$2),
          ),
        ),
        const Gap(Space.md),
        if (admin.isLoading)
          const SkeletonList(itemHeight: 130)
        else if (items.isEmpty)
          EmptyState(
            icon: Icons.person_search_outlined,
            title: 'Nobody found',
            message: _search.text.isEmpty && _status == null
                ? 'Accounts will appear here after people register.'
                : 'Try a different search or filter.',
          )
        else
          for (final user in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: _AccountCard(user: user),
            ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user});

  final AppUser user;

  Future<void> _suspend(BuildContext context, AdminProvider admin) async {
    final confirmed = await confirmAction(
      context,
      title: 'Suspend ${user.name}?',
      message: 'They will be signed out and unable to sign in.',
      confirmLabel: 'Suspend',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runWithFeedback(
      context,
      () => admin.setActive(user, false),
      successMessage: 'Account suspended',
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();
    final (label, tone) = switch (user.status) {
      AccountStatus.active => ('Active', Tone.success),
      AccountStatus.pending => ('Pending', Tone.warning),
      AccountStatus.suspended => ('Suspended', Tone.danger),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(user.name, size: 46),
              const Gap(Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isEmpty ? 'Unnamed user' : user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.subtitle,
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                    Text(
                      '${user.role.label} · ${user.city.isEmpty ? '—' : user.city}',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const Gap(Space.xs),
              StatusBadge(label, tone: tone),
            ],
          ),
          // Administrators cannot be suspended from the app.
          if (!user.isAdmin) ...[
            const Gap(Space.sm),
            switch (user.status) {
              AccountStatus.pending => Row(
                  children: [
                    Expanded(
                      child: AppButton.outline(
                        label: 'Suspend',
                        compact: true,
                        onPressed: () => _suspend(context, admin),
                      ),
                    ),
                    const Gap(Space.xs),
                    Expanded(
                      flex: 2,
                      child: AppButton.primary(
                        label: 'Approve',
                        icon: Icons.verified_rounded,
                        compact: true,
                        onPressed: () => runWithFeedback(
                          context,
                          () => admin.setApproved(user, true),
                          successMessage: '${user.name} approved',
                        ),
                      ),
                    ),
                  ],
                ),
              AccountStatus.active => AppButton.danger(
                  label: 'Suspend account',
                  compact: true,
                  onPressed: () => _suspend(context, admin),
                ),
              AccountStatus.suspended => AppButton.secondary(
                  label: 'Reactivate account',
                  compact: true,
                  onPressed: () => runWithFeedback(
                    context,
                    () => admin.setActive(user, true),
                    successMessage: 'Account reactivated',
                  ),
                ),
            },
          ],
        ],
      ),
    );
  }
}
