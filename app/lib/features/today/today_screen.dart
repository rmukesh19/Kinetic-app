import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../care/visit_details_screen.dart';
import '../plan/exercise_guide_screen.dart';
import '../profile/reminders_screen.dart';
import '../progress/daily_check_in_screen.dart';

/// Screen 05 · Today
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AppState, String>((s) => s.user.firstName);
    final plan = context.select<AppState, dynamic>((s) => s.plan);
    final visit = context.select<AppState, dynamic>((s) => s.upcomingVisit);
    final streak = context.select<AppState, int>((s) => s.streakDays);
    final water = context.select<AppState, int>((s) => s.waterGlasses);
    final progressRatio =
        (plan.completedSessionsThisWeek / plan.totalSessionsThisWeek)
            .clamp(0.0, 1.0)
            .toDouble();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MONDAY, 14 SEPTEMBER', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      Text('Hi, $user.', style: AppTypography.screenTitle),
                    ],
                  ),
                ),
                AnimatedPressScale(
                  scaleDown: 0.92,
                  onTap: () => Navigator.of(context).push(
                    kineticRoute(const RemindersScreen()),
                  ),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary,
                      size: 21,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Hero Dark Card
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkBadge,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            plan.weekLabel as String,
                            style: AppTypography.eyebrowOnDark.copyWith(
                              fontSize: 11,
                              color: AppColors.textOnDarkMuted,
                            ),
                          ),
                        ),
                        const PulseMark(color: AppColors.lime, size: 22),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      plan.sessionTitle as String,
                      style: AppTypography.heroCardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${plan.durationMinutes} min  ·  ${plan.exercises.length} guided exercises',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textOnDarkMuted,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    LimeButton(
                      label: 'Start session',
                      onTap: () => Navigator.of(context).push(
                        kineticRoute(const ExerciseGuideScreen(initialIndex: 0)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // This week section
            StaggeredEntrance(
              delayMs: 90,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('This week', style: AppTypography.sectionTitle),
                      AnimatedPressScale(
                        onTap: () => context.read<AppState>().setTab(2),
                        child: Text(
                          'View progress',
                          style: AppTypography.textLink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  KineticCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${plan.completedSessionsThisWeek} of ${plan.totalSessionsThisWeek} sessions complete',
                          style: AppTypography.cardTitle.copyWith(fontSize: 15.5),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            color: AppColors.progressTrack,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: progressRatio),
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              builder: (_, value, _) => FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Also today section
            StaggeredEntrance(
              delayMs: 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Also today', style: AppTypography.sectionTitle),
                  const SizedBox(height: 12),
                  KineticCard(
                    onTap: () => Navigator.of(context).push(
                      kineticRoute(const DailyCheckInScreen()),
                    ),
                    child: Row(
                      children: [
                        const IconBadge(icon: Icons.show_chart_rounded),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily check-in',
                                style: AppTypography.cardTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Log how your knee feels',
                                style: AppTypography.cardBody,
                              ),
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
                  const SizedBox(height: 12),
                  KineticCard(
                    onTap: () {
                      if (visit != null) {
                        Navigator.of(context).push(
                          kineticRoute(const VisitDetailsScreen()),
                        );
                      } else {
                        context.read<AppState>().setTab(3);
                      }
                    },
                    child: Row(
                      children: [
                        const IconBadge(
                          icon: Icons.videocam_outlined,
                          backgroundColor: AppColors.lavender,
                          iconColor: AppColors.lavenderIcon,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your next visit',
                                style: AppTypography.cardTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                visit != null
                                    ? '${visit.dateLabel} · ${visit.timeLabel}'
                                    : 'No visit scheduled',
                                style: AppTypography.cardBody,
                              ),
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
                  const SizedBox(height: 12),
                  // Recovery streak & hydration quick tracker
                  Row(
                    children: [
                      Expanded(
                        child: KineticCard(
                          padding: const EdgeInsets.all(14),
                          backgroundColor: AppColors.sageTint,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Streak',
                                    style: AppTypography.cardBody.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$streak days',
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Keep moving gently',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: KineticCard(
                          padding: const EdgeInsets.all(14),
                          backgroundColor: AppColors.lavender,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.water_drop_outlined,
                                    size: 18,
                                    color: AppColors.lavenderIcon,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Hydration',
                                    style: AppTypography.cardBody.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.lavenderTitle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$water / 8',
                                    style: AppTypography.sectionTitle.copyWith(
                                      color: AppColors.lavenderTitle,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _MiniStepBtn(
                                        icon: Icons.remove,
                                        onTap: context
                                            .read<AppState>()
                                            .decrementWater,
                                      ),
                                      const SizedBox(width: 6),
                                      _MiniStepBtn(
                                        icon: Icons.add,
                                        onTap: context
                                            .read<AppState>()
                                            .incrementWater,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Glasses today',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.lavenderBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStepBtn extends StatelessWidget {
  const _MiniStepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      scaleDown: 0.88,
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 15, color: AppColors.lavenderTitle),
      ),
    );
  }
}
