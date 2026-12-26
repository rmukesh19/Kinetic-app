import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';

/// Screen 18 · Reset password
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController(text: 'maya@example.com');
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    await context.read<AppState>().requestPasswordReset(_emailController.text);
    if (!mounted) return;
    setState(() => _sent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reset link sent to ${_emailController.text.trim()}',
          style: AppTypography.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleBackButton(),
              const SizedBox(height: 22),
              StaggeredEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ACCOUNT ACCESS', style: AppTypography.eyebrow),
                    const SizedBox(height: 8),
                    Text('Reset your password', style: AppTypography.screenTitle),
                    const SizedBox(height: 8),
                    Text(
                      'Enter the email you use for Kinetic. I’ll send you a link to choose a new password.',
                      style: AppTypography.subtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              StaggeredEntrance(
                delayMs: 80,
                child: KineticTextField(
                  label: 'Email address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  suffixIcon: const Icon(
                    Icons.mail_outline_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              StaggeredEntrance(
                delayMs: 140,
                child: PrivacyBanner(
                  icon: _sent
                      ? Icons.mark_email_read_outlined
                      : Icons.mail_outline_rounded,
                  title: _sent ? 'Check your inbox' : 'Can’t find the email?',
                  body: _sent
                      ? 'I’ve sent password reset instructions to your email address.'
                      : 'Check your spam folder or make sure you entered the right address.',
                ),
              ),
              const Spacer(),
              StaggeredEntrance(
                delayMs: 200,
                child: PrimaryButton(
                  label: _sent ? 'Resend link' : 'Send reset link',
                  onTap: _sendReset,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: AnimatedPressScale(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('Back to sign in', style: AppTypography.textLink),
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
