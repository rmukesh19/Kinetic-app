import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../progress/daily_check_in_screen.dart';
import '../shell/main_shell.dart';

/// Screen 08 · Session complete
class SessionCompleteScreen extends StatefulWidget {
  const SessionCompleteScreen({super.key});

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _badgeController;

  @override
  void initState() {
    super.initState();
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AppState, String>((s) => s.user.firstName);
    final plan = context.select<AppState, dynamic>((s) => s.plan);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleBackButton(),
                  Text('Session complete', style: AppTypography.textLink),
                ],
              ),
              const SizedBox(height: 18),

              // Celebratory dark card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _badgeController,
                        curve: Curves.elasticOut,
                      ),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.lime,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      plan.weekLabel as String,
                      style: AppTypography.eyebrowOnDark,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nice work, $user!',
                      style: AppTypography.heroCardTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You finished your knee mobility session.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  Expanded(
                    child: KineticCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${plan.exercises.length} of ${plan.exercises.length}',
                            style: AppTypography.statValue,
                          ),
                          const SizedBox(height: 4),
                          Text('Exercises', style: AppTypography.cardBody),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KineticCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${plan.durationMinutes} min',
                            style: AppTypography.statValue,
                          ),
                          const SizedBox(height: 4),
                          Text('Session time', style: AppTypography.cardBody),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const PrivacyBanner(
                icon: Icons.show_chart_rounded,
                title: 'How did it feel?',
                body:
                    'A quick check-in helps your care team follow your recovery.',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Log how I feel',
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const DailyCheckInScreen()),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedPressScale(
                onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  kineticRoute(const MainShell()),
                  (_) => false,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('Back to Today', style: AppTypography.textLink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
