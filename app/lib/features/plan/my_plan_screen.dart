import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';
import 'exercise_guide_screen.dart';

/// Screen 06 · My plan (enhanced with category filter chips & completion pill)
class MyPlanScreen extends StatefulWidget {
  const MyPlanScreen({super.key});

  @override
  State<MyPlanScreen> createState() => _MyPlanScreenState();
}

class _MyPlanScreenState extends State<MyPlanScreen> {
  static const _categories = ['All', 'Mobility', 'Strength', 'Control'];
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final plan = context.select<AppState, RecoveryPlan>((s) => s.plan);
    final completedCount = plan.exercises.where((e) => e.completed).length;
    final filtered = _selectedCategory == 'All'
        ? plan.exercises
        : plan.exercises
            .where((e) => e.category == _selectedCategory)
            .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR RECOVERY PLAN', style: AppTypography.eyebrow),
            const SizedBox(height: 6),
            Text('My plan', style: AppTypography.screenTitle),
            const SizedBox(height: 8),
            Text(
              'Your physiotherapist updates this plan as you recover.',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: 20),

            // Plan Hero Card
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
                        Text(plan.weekSpanLabel, style: AppTypography.eyebrowOnDark),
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
                            '$completedCount/${plan.exercises.length} done',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.lime,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plan.title,
                      style: AppTypography.heroCardTitle.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      plan.focusLabel,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Category filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final selected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              selected ? AppColors.primary : AppColors.sageTint,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          cat,
                          style: AppTypography.pill.copyWith(
                            color: selected ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),

            // Exercises header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today’s exercises', style: AppTypography.sectionTitle),
                Text(
                  '${plan.durationMinutes} min',
                  style: AppTypography.textLink,
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...List.generate(filtered.length, (index) {
              final exercise = filtered[index];
              final originalIndex = plan.exercises.indexOf(exercise);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StaggeredEntrance(
                  delayMs: 40 + index * 50,
                  child: KineticCard(
                    selected: exercise.completed,
                    onTap: () => Navigator.of(context).push(
                      kineticRoute(
                        ExerciseGuideScreen(
                          initialIndex: originalIndex < 0 ? 0 : originalIndex,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: Icons.play_arrow_outlined,
                          backgroundColor: exercise.completed
                              ? Colors.transparent
                              : AppColors.iconSage,
                          iconColor: AppColors.primary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exercise.title,
                                style: AppTypography.cardTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${exercise.subtitle} · ${exercise.category}',
                                style: AppTypography.cardBody,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          exercise.completed
                              ? Icons.check_rounded
                              : Icons.chevron_right_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 6),
            StaggeredEntrance(
              delayMs: 220,
              child: PrivacyBanner(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'A note from ${plan.therapistNoteAuthor}',
                body: plan.therapistNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
