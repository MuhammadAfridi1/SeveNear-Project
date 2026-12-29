import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/ui.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Profile screen shared by every role.
///
/// [onBack] is given when the page is opened from somewhere other than a
/// bottom-navigation tab (e.g. from the admin console).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.onBack});

  final VoidCallback? onBack;

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to use ServeNear.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (confirmed) await auth.signOut();
  }

  Future<void> _editProfile(BuildContext context, AppUser user) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditProfileSheet(user: user),
    );
    if (saved == true && context.mounted) {
      showAppSnack(context, 'Profile updated');
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: '1.0.0',
      applicationIcon: const LogoTile(size: 48),
      applicationLegalese: 'Local services. Simple bookings.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return AppPage(
      onBack: onBack,
      title: 'Profile',
      children: [
        _ProfileCard(user: user),
        if (user.isProvider && !user.isApproved) ...[
          const Gap(Space.md),
          const InfoBanner(
            'Our team is reviewing your account. You can publish services '
            'once it is approved.',
            title: 'Verification in progress',
            icon: Icons.hourglass_top_rounded,
            tone: Tone.warning,
          ),
        ],

        const SectionHeader('Account details'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              _InfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: user.email),
              const Divider(),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: user.phone.isEmpty ? '—' : user.phone,
              ),
              const Divider(),
              _InfoRow(
                icon: Icons.location_city_rounded,
                label: 'City',
                value: user.city.isEmpty ? '—' : user.city,
              ),
            ],
          ),
        ),

        const SectionHeader('Settings'),
        MenuTile(
          icon: Icons.edit_outlined,
          title: 'Edit profile',
          subtitle: 'Name, phone number and city',
          onTap: () => _editProfile(context, user),
        ),
        const Gap(Space.xs),
        MenuTile(
          icon: Icons.info_outline_rounded,
          color: AppColors.muted,
          title: 'About ServeNear',
          subtitle: 'Version and licences',
          onTap: () => _showAbout(context),
        ),
        const Gap(Space.xs),
        MenuTile(
          icon: Icons.logout_rounded,
          title: 'Sign out',
          destructive: true,
          onTap: () => _confirmSignOut(context),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final (badge, tone, icon) = switch (user.role) {
      UserRole.customer => ('Customer', Tone.brand, Icons.person_rounded),
      UserRole.provider => user.isApproved
          ? ('Verified provider', Tone.success, Icons.verified_rounded)
          : ('Provider · pending', Tone.warning, Icons.hourglass_top_rounded),
      UserRole.admin => ('Administrator', Tone.accent, Icons.shield_rounded),
    };
    return AppCard(
      raised: true,
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        children: [
          InitialsAvatar(user.name, size: 80),
          const Gap(Space.sm),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: AppText.headline.copyWith(fontSize: 22),
          ),
          const Gap(Space.xs),
          StatusBadge(badge, tone: tone, icon: icon),
          if (user.createdAt != null) ...[
            const Gap(Space.xs),
            Text(
              'Member since ${Formatters.date(user.createdAt!)}',
              style: AppText.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.muted),
          const Gap(Space.sm),
          Text(label, style: AppText.caption),
          const Gap(Space.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for editing name, phone and city.
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.user});

  final AppUser user;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late String _city = AppConstants.cities.contains(widget.user.city)
      ? widget.user.city
      : AppConstants.defaultCity;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final ok = await auth.updateProfile(
      name: _name.text,
      phone: _phone.text,
      city: _city,
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop(true);
    } else {
      showAppSnack(context, auth.error ?? 'Could not update profile.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        0,
        context.pagePadding,
        keyboard + Space.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit profile', style: AppText.title),
              const Gap(Space.lg),
              AppTextField(
                label: 'Full name',
                controller: _name,
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, 'Full name'),
              ),
              AppTextField(
                label: 'Phone number',
                controller: _phone,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              AppDropdown<String>(
                label: 'City',
                value: _city,
                icon: Icons.location_city_rounded,
                items: [
                  for (final city in AppConstants.cities)
                    DropdownMenuItem(value: city, child: Text(city)),
                ],
                onChanged: (value) => setState(() => _city = value ?? _city),
              ),
              const Gap(Space.xs),
              AppButton.primary(label: 'Save changes', loading: busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
