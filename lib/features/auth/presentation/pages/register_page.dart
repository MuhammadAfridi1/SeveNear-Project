import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/ui.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_provider.dart';

/// Create an account as a customer or a provider.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  UserRole _role = UserRole.customer;
  String _city = AppConstants.defaultCity;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _password.text,
      city: _city,
      role: _role,
    );
    if (!mounted || ok) return; // On success the router redirects.
    showAppSnack(
      context,
      auth.error ?? 'Could not create the account.',
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);
    return AppPage(
      onBack: () => context.go(AppRoutes.welcome),
      title: 'Create your account',
      subtitle: 'It takes less than a minute.',
      children: [
        Text('I want to', style: AppText.label),
        const Gap(Space.xs),
        // Admin is intentionally not offered here.
        Row(
          children: [
            Expanded(
              child: _RoleCard(
                icon: Icons.home_repair_service_rounded,
                title: 'Get help',
                caption: 'Book local pros',
                selected: _role == UserRole.customer,
                onTap: () => setState(() => _role = UserRole.customer),
              ),
            ),
            const Gap(Space.sm),
            Expanded(
              child: _RoleCard(
                icon: Icons.engineering_rounded,
                title: 'Offer services',
                caption: 'Find new customers',
                selected: _role == UserRole.provider,
                onTap: () => setState(() => _role = UserRole.provider),
              ),
            ),
          ],
        ),
        const Gap(Space.lg),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Full name',
                controller: _name,
                hint: 'e.g. Ayesha Malik',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (v) => Validators.required(v, 'Full name'),
              ),
              AppTextField(
                label: 'Email address',
                controller: _email,
                hint: 'you@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              AppTextField(
                label: 'Phone number',
                controller: _phone,
                hint: '03XX XXXXXXX',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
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
              AppTextField(
                label: 'Password',
                controller: _password,
                hint: 'At least ${AppConstants.minPasswordLength} characters',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
              if (_role == UserRole.provider) ...[
                const InfoBanner(
                  'Our team reviews new provider accounts. You can publish '
                  'services as soon as you are approved.',
                  title: 'Quick verification',
                  icon: Icons.verified_user_outlined,
                ),
                const Gap(Space.md),
              ],
              AppButton.primary(
                label: 'Create account',
                loading: busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
        const Gap(Space.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Already have an account?', style: AppText.body.copyWith(color: AppColors.muted)),
            TextButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Sign in'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Big selectable card for choosing customer vs provider.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.lg),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBox(icon, size: 40),
                    const Spacer(),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ],
                ),
                const Gap(Space.sm),
                Text(title, style: AppText.subtitle),
                Text(caption, style: AppText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
