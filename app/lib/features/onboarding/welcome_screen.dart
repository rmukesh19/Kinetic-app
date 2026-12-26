import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../auth/sign_in_screen.dart';
import 'recovery_goals_screen.dart';

/// Screen 01 · Welcome
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand logo row
              StaggeredEntrance(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const PulseMark(
                        color: AppColors.lime,
                        size: 24,
                        strokeWidth: 2.2,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('kinetic.', style: AppTypography.wordmark),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Hero photo
              Expanded(
                flex: 6,
                child: StaggeredEntrance(
                  delayMs: 80,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        'assets/images/welcome_hero.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Copy
              StaggeredEntrance(
                delayMs: 160,
                child: Text('PHYSIO AT YOUR PACE', style: AppTypography.eyebrow),
              ),
              const SizedBox(height: 8),
              StaggeredEntrance(
                delayMs: 210,
                child: Text(
                  'A little stronger\nevery day.',
                  style: AppTypography.displayHero,
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                delayMs: 260,
                child: Text(
                  'Guided exercises, simple check-ins, and a\nphysiotherapist in your corner.',
                  style: AppTypography.subtitle,
                ),
              ),
              const Spacer(flex: 1),

              // Actions
              StaggeredEntrance(
                delayMs: 320,
                child: PrimaryButton(
                  label: 'Get started',
                  onTap: () => Navigator.of(context).push(
                    kineticRoute(const RecoveryGoalsScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                delayMs: 360,
                child: Center(
                  child: AnimatedPressScale(
                    onTap: () => Navigator.of(context).push(
                      kineticRoute(const SignInScreen()),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Text(
                        'I already have an account',
                        style: AppTypography.textLink,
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
