import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import 'starting_point_screen.dart';

/// Screen 03 · Recovery goals (Step 1 of 2)
class RecoveryGoalsScreen extends StatelessWidget {
  const RecoveryGoalsScreen({super.key});

  static const _goals = [
    (
      title: 'Move with less pain',
      subtitle: 'Make everyday movement more comfortable.',
      icon: Icons.monitor_heart_outlined,
      tint: AppColors.iconSage,
      isPulse: true,
    ),
    (
      title: 'Return to sport',
      subtitle: 'Build confidence for training and play.',
      icon: Icons.track_changes_rounded,
      tint: AppColors.iconSage,
      isPulse: false,
    ),
    (
      title: 'Recover after surgery',
      subtitle: 'Follow a plan set by your care team.',
      icon: Icons.favorite_border_rounded,
      tint: AppColors.lavender,
      isPulse: false,
    ),
    (
      title: 'Build strength and mobility',
      subtitle: 'Move more easily in day-to-day life.',
      icon: Icons.show_chart_rounded,
      tint: AppColors.iconSage,
      isPulse: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedGoal = context.select<AppState, String>((s) => s.user.goal);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleBackButton(),
                  StatusPill(label: 'Step 1 of 2'),
                ],
              ),
              const SizedBox(height: 22),
              StaggeredEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PERSONALIZE YOUR PLAN', style: AppTypography.eyebrow),
                    const SizedBox(height: 8),
                    Text(
                      'What do you want\nto get back to?',
                      style: AppTypography.screenTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose the goal that matters most to you.',
                      style: AppTypography.subtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: _goals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _goals[index];
                    final selected = item.title == selectedGoal;
                    return StaggeredEntrance(
                      delayMs: 60 + index * 55,
                      child: KineticCard(
                        selected: selected,
                        onTap: () =>
                            context.read<AppState>().selectGoal(item.title),
                        child: Row(
                          children: [
                            if (item.isPulse)
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.sageSelected
                                      : item.tint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: const PulseMark(
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              )
                            else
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
                                  Text(
                                    item.title,
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.subtitle,
                                    style: AppTypography.cardBody,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Icon(
                                selected
                                    ? Icons.check_rounded
                                    : Icons.chevron_right_rounded,
                                key: ValueKey(selected),
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Continue',
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const StartingPointScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
