import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import 'daily_check_in_screen.dart';

/// Screen 20 · Check-in history
class CheckInHistoryScreen extends StatelessWidget {
  const CheckInHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<AppState>().checkIns;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleBackButton(),
              const SizedBox(height: 20),
              Text('RECOVERY INSIGHTS', style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text('Check-in history', style: AppTypography.screenTitle),
              const SizedBox(height: 8),
              Text(
                'Review the discomfort scores you’ve shared with your care team.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return StaggeredEntrance(
                      delayMs: index * 45,
                      child: KineticCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.dateLabel,
                                    style: AppTypography.cardTitle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.note,
                                    style: AppTypography.cardBody,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sageTint,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${entry.discomfort}/10',
                                style: AppTypography.pill.copyWith(
                                  fontSize: 13.5,
                                ),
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
                label: 'New check-in',
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const DailyCheckInScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
