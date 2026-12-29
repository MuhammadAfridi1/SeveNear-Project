import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../providers/auth_provider.dart';

/// Sign in with email and password.
///
/// The user's role is read from their profile after sign-in, and the router
/// then sends them to the right area automatically.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final AuthProvider _auth;

  @override
  void initState() {
    super.initState();
    // Errors can arrive at any time: a wrong password, or "account
    // suspended" right after a successful sign-in. Show each one once.
    _auth = context.read<AuthProvider>()..addListener(_showError);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showError());
  }

  void _showError() {
    final error = _auth.error;
    if (!mounted || error == null || _auth.isBusy) return;
    showAppSnack(context, error, isError: true);
    _auth.clearError();
  }

  @override
  void dispose() {
    _auth.removeListener(_showError);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // On success the router redirects; on failure [_showError] reports it.
    await _auth.signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);
    return AppPage(
      onBack: () => context.go(AppRoutes.welcome),
      children: [
        const Align(alignment: Alignment.centerLeft, child: LogoTile(size: 56)),
        const Gap(Space.lg),
        const PageTitle(
          'Welcome back',
          subtitle: 'Sign in to book or manage your services.',
        ),
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  label: 'Password',
                  controller: _password,
                  hint: 'Your password',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.password,
                  onSubmitted: (_) => _submit(),
                ),
                const Gap(Space.xs),
                AppButton.primary(
                  label: 'Sign in',
                  loading: busy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
        const Gap(Space.lg),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('New to ServeNear?', style: AppText.body.copyWith(color: AppColors.muted)),
            TextButton(
              onPressed: () => context.go(AppRoutes.register),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ],
    );
  }
}
