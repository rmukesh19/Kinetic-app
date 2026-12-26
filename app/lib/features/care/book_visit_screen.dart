import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import 'visit_confirmed_screen.dart';

/// Screen 12 · Book a visit
class BookVisitScreen extends StatefulWidget {
  const BookVisitScreen({super.key});

  @override
  State<BookVisitScreen> createState() => _BookVisitScreenState();
}

class _BookVisitScreenState extends State<BookVisitScreen> {
  static const _dates = [
    (
      day: 'Mon',
      num: '14',
      label: 'Mon, 14 Sep',
      full: 'Monday, 14 September',
      iso: '2026-09-14',
    ),
    (
      day: 'Tue',
      num: '15',
      label: 'Tue, 15 Sep',
      full: 'Tuesday, 15 September',
      iso: '2026-09-15',
    ),
    (
      day: 'Wed',
      num: '16',
      label: 'Wed, 16 Sep',
      full: 'Wednesday, 16 September',
      iso: '2026-09-16',
    ),
    (
      day: 'Thu',
      num: '17',
      label: 'Thu, 17 Sep',
      full: 'Thursday, 17 September',
      iso: '2026-09-17',
    ),
    (
      day: 'Fri',
      num: '18',
      label: 'Fri, 18 Sep',
      full: 'Friday, 18 September',
      iso: '2026-09-18',
    ),
  ];

  static const _times = ['9:00 AM', '10:30 AM', '2:00 PM'];

  int _selectedDateIndex = 4; // Fri 18
  String _selectedTime = '10:30 AM';

  Future<void> _confirm() async {
    final date = _dates[_selectedDateIndex];
    final visit = await context.read<AppState>().bookVisit(
          dateLabel: date.label,
          fullDateLabel: date.full,
          isoDate: date.iso,
          timeLabel: _selectedTime,
        );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      kineticRoute(VisitConfirmedScreen(visit: visit)),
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
              const CircleBackButton(),
              const SizedBox(height: 22),
              Text('FOLLOW-UP APPOINTMENT', style: AppTypography.eyebrow),
              const SizedBox(height: 8),
              Text('Book a visit', style: AppTypography.screenTitle),
              const SizedBox(height: 8),
              Text(
                'Choose a date and time for a video visit with Priya Mehta, PT.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 18),

              // Visit type card
              KineticCard(
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.videocam_outlined),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Video follow-up', style: AppTypography.cardTitle),
                        const SizedBox(height: 2),
                        Text('25 minutes', style: AppTypography.cardBody),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Date picker card
              KineticCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('September 2026', style: AppTypography.sectionTitle),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_dates.length, (i) {
                        final date = _dates[i];
                        final selected = i == _selectedDateIndex;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i == 4 ? 0 : 8),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedDateIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.sageTint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      date.day,
                                      style: AppTypography.caption.copyWith(
                                        color: selected
                                            ? AppColors.textOnDarkMuted
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      date.num,
                                      style: AppTypography.cardTitle.copyWith(
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Available times', style: AppTypography.sectionTitle),
                  Text('Local time', style: AppTypography.textLink),
                ],
              ),
              const SizedBox(height: 14),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _times.map((time) {
                  final selected = time == _selectedTime;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTime = time),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.sageTint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        time,
                        style: AppTypography.pill.copyWith(
                          color: selected ? Colors.white : AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Confirm visit',
                trailingIcon: Icons.check_rounded,
                onTap: _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
