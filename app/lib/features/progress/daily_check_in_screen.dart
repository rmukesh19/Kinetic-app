import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';

/// Screen 10 · Daily check-in
class DailyCheckInScreen extends StatefulWidget {
  const DailyCheckInScreen({super.key});

  @override
  State<DailyCheckInScreen> createState() => _DailyCheckInScreenState();
}

class _DailyCheckInScreenState extends State<DailyCheckInScreen> {
  static const _movements = ['Harder', 'About the same', 'Easier'];

  int _discomfort = 4;
  String _movement = 'About the same';
  final _noteController =
      TextEditingController(text: 'A little stiff after my walk.');

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AppState>().addCheckIn(
          discomfort: _discomfort,
          movement: _movement,
          note: _noteController.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Check-in saved for your care team.',
          style: AppTypography.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    Navigator.of(context).maybePop();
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleBackButton(),
                  StatusPill(label: '14 Sep'),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('QUICK UPDATE', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      Text('Daily check-in', style: AppTypography.screenTitle),
                      const SizedBox(height: 8),
                      Text(
                        'Let your care team know how your knee feels today.',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 20),
                      StaggeredEntrance(
                        child: KineticCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How much discomfort?',
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 16),
                              DiscomfortScale(
                                value: _discomfort,
                                onChanged: (v) =>
                                    setState(() => _discomfort = v),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      StaggeredEntrance(
                        delayMs: 80,
                        child: KineticCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How was movement?',
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _movements.map((label) {
                                  final selected = label == _movement;
                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _movement = label),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.sageTint,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Text(
                                        label,
                                        style: AppTypography.pill.copyWith(
                                          color: selected
                                              ? Colors.white
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      StaggeredEntrance(
                        delayMs: 140,
                        child: KineticTextField(
                          label: 'Note for your physiotherapist (optional)',
                          controller: _noteController,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Save check-in',
                trailingIcon: Icons.check_rounded,
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
