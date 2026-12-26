import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/discomfort_chart.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import 'check_in_history_screen.dart';

/// Screen 09 · Progress
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool _isMonth = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final latest = state.latestDiscomfort;
    final completed = _isMonth ? 9 : state.plan.completedSessionsThisWeek;
    final total = _isMonth ? 12 : state.plan.totalSessionsThisWeek;

    final chartPoints = _isMonth
        ? [
            const TrendPoint(label: '24 Aug', value: 8),
            const TrendPoint(label: '31 Aug', value: 7),
            const TrendPoint(label: '7 Sep', value: 6),
            TrendPoint(label: '14 Sep', value: latest.toDouble()),
          ]
        : state.checkIns
            .take(4)
            .toList()
            .reversed
            .map(
              (ci) => TrendPoint(
                label: ci.shortDateLabel,
                value: ci.discomfort.toDouble(),
              ),
            )
            .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RECOVERY INSIGHTS', style: AppTypography.eyebrow),
            const SizedBox(height: 6),
            Text('Your progress', style: AppTypography.screenTitle),
            const SizedBox(height: 8),
            Text(
              'See how your recovery is changing over time.',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: 16),

            // Period filter chips
            Row(
              children: [
                _FilterPill(
                  label: 'This week',
                  selected: !_isMonth,
                  onTap: () => setState(() => _isMonth = false),
                ),
                const SizedBox(width: 10),
                _FilterPill(
                  label: 'Last 4 weeks',
                  selected: _isMonth,
                  onTap: () => setState(() => _isMonth = true),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Summary metric cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.sageTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completed / $total',
                          style: AppTypography.statValue,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sessions complete',
                          style: AppTypography.cardBody,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$latest / 10',
                          style: AppTypography.statValue,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Latest discomfort',
                          style: AppTypography.cardBody,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Discomfort Trend Card
            StaggeredEntrance(
              child: KineticCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Discomfort trend', style: AppTypography.sectionTitle),
                    const SizedBox(height: 4),
                    Text(
                      _isMonth
                          ? 'Check-in scores · 24 Aug–14 Sep'
                          : 'Check-in scores · 8–14 Sep',
                      style: AppTypography.cardBody,
                    ),
                    const SizedBox(height: 18),
                    DiscomfortTrendChart(points: chartPoints),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Check-in history card
            StaggeredEntrance(
              delayMs: 120,
              child: KineticCard(
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const CheckInHistoryScreen()),
                ),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.receipt_long_outlined),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check-in history',
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${state.checkIns.length} entries this week',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.sageTint,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: AppTypography.pill.copyWith(
            color: selected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
