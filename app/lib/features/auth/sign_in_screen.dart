import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';
import 'create_account_screen.dart';
import 'reset_password_screen.dart';

/// Polished, user-friendly Sign in screen with Email/Phone mode toggle
/// and official 4-color Google authentication button.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _identifierController =
      TextEditingController(text: 'maya@example.com');
  final _passwordController = TextEditingController(text: 'Kinetic@123');
  bool _usePhone = false;
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchMode(bool usePhone) {
    if (_usePhone == usePhone) return;
    setState(() {
      _usePhone = usePhone;
      _error = null;
      _identifierController.text =
          usePhone ? '+91 98765 43210' : 'maya@example.com';
    });
  }

  Future<void> _submit() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    if (identifier.isEmpty || password.isEmpty) {
      setState(
        () => _error =
            'Please enter your ${_usePhone ? 'phone number' : 'email'} and password.',
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await context.read<AppState>().signIn(identifier, password);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      setState(() => _error = context.read<AppState>().lastAuthError);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      kineticRoute(const MainShell()),
      (_) => false,
    );
  }

  Future<void> _googleSignIn() async {
    setState(() {
      _googleLoading = true;
      _error = null;
    });
    final ok = await context.read<AppState>().signInWithGoogle();
    if (!mounted) return;
    setState(() => _googleLoading = false);
    if (!ok) {
      setState(() => _error = context.read<AppState>().lastAuthError);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      kineticRoute(const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (canPop) ...[
                              const CircleBackButton(),
                              const SizedBox(width: 12),
                            ],
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: const PulseMark(
                                color: AppColors.lime,
                                size: 22,
                                strokeWidth: 2.2,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('kinetic.', style: AppTypography.wordmark),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sageTint,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text('Secure', style: AppTypography.pill),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),

                    // Welcome heading
                    StaggeredEntrance(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR RECOVERY SPACE',
                            style: AppTypography.eyebrow,
                          ),
                          const SizedBox(height: 8),
                          Text('Welcome back', style: AppTypography.screenTitle),
                          const SizedBox(height: 8),
                          Text(
                            'Sign in to continue your guided recovery plan and stay connected with your care team.',
                            style: AppTypography.subtitle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Elevated Sign-In Card
                    StaggeredEntrance(
                      delayMs: 70,
                      child: KineticCard(
                        padding: const EdgeInsets.all(18),
                        borderRadius: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Email / Phone segmented switcher
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _ModeTab(
                                      label: 'Email',
                                      icon: Icons.mail_outline_rounded,
                                      selected: !_usePhone,
                                      onTap: () => _switchMode(false),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _ModeTab(
                                      label: 'Phone',
                                      icon: Icons.phone_outlined,
                                      selected: _usePhone,
                                      onTap: () => _switchMode(true),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (_error != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(11),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.danger.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _error!,
                                  style: AppTypography.cardBody.copyWith(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],

                            KineticTextField(
                              label: _usePhone
                                  ? 'Phone number'
                                  : 'Email address',
                              controller: _identifierController,
                              hintText: _usePhone
                                  ? '+91 98765 43210'
                                  : 'maya@example.com',
                              keyboardType: _usePhone
                                  ? TextInputType.phone
                                  : TextInputType.emailAddress,
                              suffixIcon: Icon(
                                _usePhone
                                    ? Icons.phone_outlined
                                    : Icons.mail_outline_rounded,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),

                            KineticTextField(
                              label: 'Password',
                              controller: _passwordController,
                              obscureText: _obscure,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            const SizedBox(height: 10),

                            Align(
                              alignment: Alignment.centerRight,
                              child: AnimatedPressScale(
                                onTap: () => Navigator.of(context).push(
                                  kineticRoute(const ResetPasswordScreen()),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    'Forgot password?',
                                    style: AppTypography.textLink.copyWith(
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            PrimaryButton(
                              label: 'Sign in',
                              isLoading: _loading,
                              onTap: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Divider
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR CONTINUE WITH',
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Official 4-color Google Button
                    StaggeredEntrance(
                      delayMs: 140,
                      child: GoogleAuthButton(
                        label: 'Continue with Google',
                        isLoading: _googleLoading,
                        onTap: _googleSignIn,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Privacy card
                    const StaggeredEntrance(
                      delayMs: 180,
                      child: PrivacyBanner(
                        icon: Icons.lock_outline_rounded,
                        title: 'Protected & private health data',
                        body:
                            'Encrypted sign-in, rate-limit protection, and private care-team access only.',
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Bottom Sign Up prompt
                    Center(
                      child: AnimatedPressScale(
                        onTap: () => Navigator.of(context).push(
                          kineticRoute(const CreateAccountScreen()),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: RichText(
                            text: TextSpan(
                              style: AppTypography.cardBody.copyWith(
                                fontSize: 14.5,
                              ),
                              children: [
                                const TextSpan(text: 'New to Kinetic?  '),
                                TextSpan(
                                  text: 'Create an account',
                                  style: AppTypography.textLink.copyWith(
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: AppColors.navShadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.pill.copyWith(
                fontSize: 13.5,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
