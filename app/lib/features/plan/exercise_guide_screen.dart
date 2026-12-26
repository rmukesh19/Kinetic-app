import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import 'session_complete_screen.dart';

/// Screen 07 · Exercise guide
class ExerciseGuideScreen extends StatefulWidget {
  const ExerciseGuideScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<ExerciseGuideScreen> createState() => _ExerciseGuideScreenState();
}

class _ExerciseGuideScreenState extends State<ExerciseGuideScreen> {
  late int _currentIndex;
  bool _playing = false;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsedSeconds++);
      });
    } else {
      _timer?.cancel();
    }
  }

  Future<void> _markComplete() async {
    _timer?.cancel();
    final state = context.read<AppState>();
    final exercises = state.plan.exercises;
    final current = exercises[_currentIndex];
    final allComplete = await state.completeExercise(current.id);
    if (!mounted) return;

    if (_currentIndex < exercises.length - 1 && !allComplete) {
      setState(() {
        _currentIndex++;
        _playing = false;
        _elapsedSeconds = 0;
      });
    } else {
      Navigator.of(context).pushReplacement(
        kineticRoute(const SessionCompleteScreen()),
      );
    }
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final exercises = context.read<AppState>().plan.exercises;
    final exercise = exercises[_currentIndex.clamp(0, exercises.length - 1)];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleBackButton(),
                  StatusPill(
                    label: 'Exercise ${_currentIndex + 1} of ${exercises.length}',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GUIDED EXERCISE', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          exercise.title,
                          key: ValueKey(exercise.id),
                          style: AppTypography.screenTitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${exercise.bodyArea}  ·  ${exercise.category}',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 16),

                      // Instructional preview with animated play button
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 10,
                              child: Image.asset(
                                exercise.imageAsset,
                                fit: BoxFit.cover,
                              ),
                            ),
                            AnimatedPressScale(
                              onTap: _togglePlay,
                              scaleDown: 0.92,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: AppColors.lime,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  _playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_outlined,
                                  size: 28,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            if (_playing || _elapsedSeconds > 0)
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _formatTimer(_elapsedSeconds),
                                    style: AppTypography.pill.copyWith(
                                      color: AppColors.lime,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sets / Reps / Rest metric tiles
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              value: '${exercise.sets}',
                              label: 'Sets',
                              color: AppColors.sageTint,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricTile(
                              value: '${exercise.repsPerSet}',
                              label: 'Reps per set',
                              color: AppColors.lavender,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricTile(
                              value: '${exercise.restSeconds} s',
                              label: 'Rest',
                              color: AppColors.warmTint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      Text('How to do it', style: AppTypography.sectionTitle),
                      const SizedBox(height: 10),
                      ...List.generate(
                        exercise.steps.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '${i + 1}. ${exercise.steps[i]}',
                            style: AppTypography.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrivacyBanner(
                        icon: Icons.help_outline_rounded,
                        title: exercise.safetyTitle,
                        body: exercise.safetyBody,
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Mark exercise complete',
                trailingIcon: Icons.check_rounded,
                onTap: _markComplete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 12, 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTypography.statValue),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.cardBody.copyWith(fontSize: 12.5)),
        ],
      ),
    );
  }
}
