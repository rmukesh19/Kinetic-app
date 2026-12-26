import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';
import '../auth/sign_in_screen.dart';
import 'help_support_screen.dart';
import 'personal_details_screen.dart';
import 'reminders_screen.dart';
import 'security_privacy_screen.dart';

/// Screen 15 · Profile (enhanced with Age, Phone, Security Center, Help & Support)
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AppState, UserProfile>((s) => s.user);
    final metaParts = <String>[
      if (user.age != null) 'Age ${user.age}',
      if (user.phone.isNotEmpty) user.phone,
    ];

    final settings = [
      (
        title: 'Personal details',
        subtitle: 'Name, age, phone & emergency contact',
        icon: Icons.person_outline_rounded,
        tint: AppColors.iconSage,
        onTap: () => Navigator.of(context).push(
          kineticRoute(const PersonalDetailsScreen()),
        ),
      ),
      (
        title: 'Reminders',
        subtitle: 'Exercises, check-ins and visits',
        icon: Icons.notifications_none_rounded,
        tint: AppColors.iconSage,
        onTap: () => Navigator.of(context).push(
          kineticRoute(const RemindersScreen()),
        ),
      ),
      (
        title: 'Privacy & security',
        subtitle: 'PIN lock, 2FA, password & data export',
        icon: Icons.verified_user_outlined,
        tint: AppColors.iconSage,
        onTap: () => Navigator.of(context).push(
          kineticRoute(const SecurityPrivacyScreen()),
        ),
      ),
      (
        title: 'Help and support',
        subtitle: 'FAQs, safety guide & care-team chat',
        icon: Icons.help_outline_rounded,
        tint: AppColors.lavender,
        onTap: () => Navigator.of(context).push(
          kineticRoute(const HelpSupportScreen()),
        ),
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR ACCOUNT', style: AppTypography.eyebrow),
            const SizedBox(height: 6),
            Text('My profile', style: AppTypography.screenTitle),
            const SizedBox(height: 8),
            Text(
              'Manage your account and recovery preferences.',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: 20),

            // Patient dark card
            StaggeredEntrance(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('PATIENT PROFILE', style: AppTypography.eyebrowOnDark),
                        if (user.authProvider == 'google')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkBadge,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Google Verified',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.lime,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(user.fullName, style: AppTypography.heroCardTitle),
                    const SizedBox(height: 6),
                    Text(
                      user.email,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                    if (metaParts.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        metaParts.join(' · '),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Settings', style: AppTypography.sectionTitle),
            const SizedBox(height: 12),

            ...List.generate(settings.length, (index) {
              final item = settings[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StaggeredEntrance(
                  delayMs: 60 + index * 45,
                  child: KineticCard(
                    onTap: item.onTap,
                    child: Row(
                      children: [
                        IconBadge(
                          icon: item.icon,
                          backgroundColor: item.tint,
                          iconColor: item.tint == AppColors.lavender
                              ? AppColors.lavenderIcon
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: AppTypography.cardTitle),
                              const SizedBox(height: 2),
                              Text(item.subtitle, style: AppTypography.cardBody),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 18),
            Center(
              child: AnimatedPressScale(
                onTap: () async {
                  await context.read<AppState>().signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    kineticRoute(const SignInScreen()),
                    (_) => false,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text('Sign out', style: AppTypography.textLink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
