import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../auth/reset_password_screen.dart';

/// Privacy & Security Center: App Lock PIN, 2FA, Auth Provider status, Export Data.
class SecurityPrivacyScreen extends StatelessWidget {
  const SecurityPrivacyScreen({super.key});

  Future<void> _configurePin(BuildContext context, bool enable) async {
    final state = context.read<AppState>();
    if (!enable) {
      await state.setAppLockPin(null);
      return;
    }

    final controller = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Set 4-digit App Lock PIN', style: AppTypography.sectionTitle),
        content: TextField(
          controller: controller,
          maxLength: 4,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter 4 digits',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTypography.textLink),
          ),
          TextButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.length == 4) {
                Navigator.pop(ctx, value);
              }
            },
            child: Text('Save PIN', style: AppTypography.textLink),
          ),
        ],
      ),
    );
    controller.dispose();
    if (pin != null && pin.length == 4) {
      await state.setAppLockPin(pin);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'App Lock PIN enabled.',
            style: AppTypography.body.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
    }
  }

  void _exportData(BuildContext context) {
    final state = context.read<AppState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Recovery report summary', style: AppTypography.sectionTitle),
        content: Text(
          'Patient: ${state.user.fullName}\n'
          'Age: ${state.user.age ?? 'Not set'}\n'
          'Phone: ${state.user.phone.isEmpty ? 'Not set' : state.user.phone}\n'
          'Plan: ${state.plan.title}\n'
          'Sessions this week: ${state.plan.completedSessionsThisWeek}/${state.plan.totalSessionsThisWeek}\n'
          'Check-ins logged: ${state.checkIns.length}\n'
          'Latest discomfort: ${state.latestDiscomfort}/10',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Done', style: AppTypography.textLink),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final providerLabel = state.user.authProvider == 'google'
        ? 'Google Sign-In (Verified)'
        : 'Email / Phone + Encrypted Password';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleBackButton(),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ACCOUNT SECURITY', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      Text('Privacy & security', style: AppTypography.screenTitle),
                      const SizedBox(height: 8),
                      Text(
                        'Protect your physiotherapy records with layered authentication.',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 18),

                      const PrivacyBanner(
                        icon: Icons.verified_user_outlined,
                        title: 'Encrypted session active',
                        body:
                            'Tokens expire automatically and auth routes are rate-limited against abuse.',
                      ),
                      const SizedBox(height: 16),

                      KineticCard(
                        child: Row(
                          children: [
                            const IconBadge(icon: Icons.key_outlined),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sign-in method',
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(providerLabel, style: AppTypography.cardBody),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      KineticCard(
                        child: Row(
                          children: [
                            const IconBadge(icon: Icons.pin_outlined),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '4-digit App Lock PIN',
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.hasAppLockPin
                                        ? 'Enabled · Require PIN to unlock'
                                        : 'Off · Add an extra lock layer',
                                    style: AppTypography.cardBody,
                                  ),
                                ],
                              ),
                            ),
                            KineticToggle(
                              value: state.hasAppLockPin,
                              onChanged: (v) => _configurePin(context, v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      KineticCard(
                        child: Row(
                          children: [
                            const IconBadge(icon: Icons.security_rounded),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Two-factor authentication',
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Extra verification for new devices',
                                    style: AppTypography.cardBody,
                                  ),
                                ],
                              ),
                            ),
                            KineticToggle(
                              value: state.user.twoFactorEnabled,
                              onChanged: (v) =>
                                  context.read<AppState>().setTwoFactorEnabled(v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      KineticCard(
                        onTap: () => Navigator.of(context).push(
                          kineticRoute(const ResetPasswordScreen()),
                        ),
                        child: const Row(
                          children: [
                            IconBadge(icon: Icons.lock_reset_rounded),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Change password',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Send a secure reset link to your email',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      KineticCard(
                        onTap: () => _exportData(context),
                        child: const Row(
                          children: [
                            IconBadge(
                              icon: Icons.download_outlined,
                              backgroundColor: AppColors.lavender,
                              iconColor: AppColors.lavenderIcon,
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Export recovery summary',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'View your shareable progress report',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                      if (state.hasAppLockPin) ...[
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Lock app now',
                          trailingIcon: Icons.lock_outline_rounded,
                          onTap: () {
                            Navigator.of(context).popUntil((r) => r.isFirst);
                            state.lockApp();
                          },
                        ),
                      ],
                    ],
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
