import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';

/// Screen 04 · Starting point (Step 2 of 2)
class StartingPointScreen extends StatefulWidget {
  const StartingPointScreen({super.key});

  @override
  State<StartingPointScreen> createState() => _StartingPointScreenState();
}

class _StartingPointScreenState extends State<StartingPointScreen> {
  static const _areas = [
    'Right knee',
    'Left knee',
    'Lower back',
    'Right shoulder',
    'Ankle',
  ];

  String _selectedArea = 'Right knee';
  int _discomfort = 4;

  void _pickArea() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose area of focus', style: AppTypography.sectionTitle),
              const SizedBox(height: 12),
              ..._areas.map(
                (area) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(area, style: AppTypography.cardTitle),
                  trailing: area == _selectedArea
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedArea = area);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    await context.read<AppState>().completeOnboarding(
          bodyArea: _selectedArea,
          discomfort: _discomfort,
        );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      kineticRoute(const MainShell()),
      (_) => false,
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleBackButton(),
                  StatusPill(label: 'Step 2 of 2'),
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
                      'Find your\nstarting point',
                      style: AppTypography.screenTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This helps your physiotherapist understand how you feel today.',
                      style: AppTypography.subtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              StaggeredEntrance(
                delayMs: 80,
                child: KineticCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AREA OF FOCUS', style: AppTypography.eyebrow),
                      const SizedBox(height: 12),
                      KineticCard(
                        selected: true,
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        onTap: _pickArea,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.track_changes_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedArea,
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Selected body area',
                                    style: AppTypography.cardBody,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                delayMs: 140,
                child: KineticCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Discomfort right now',
                        style: AppTypography.sectionTitle,
                      ),
                      const SizedBox(height: 16),
                      DiscomfortScale(
                        value: _discomfort,
                        onChanged: (v) => setState(() => _discomfort = v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const StaggeredEntrance(
                delayMs: 200,
                child: PrivacyBanner(
                  icon: Icons.lock_outline_rounded,
                  title: 'Only shared with your care team',
                  body: 'You can update this at any time.',
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Save and continue',
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
