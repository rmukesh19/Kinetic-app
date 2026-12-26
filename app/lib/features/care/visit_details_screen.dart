import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';
import 'book_visit_screen.dart';

/// Screen 19 · Visit details
class VisitDetailsScreen extends StatelessWidget {
  const VisitDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visit = context.select<AppState, VisitAppointment?>(
          (s) => s.upcomingVisit,
        ) ??
        VisitAppointment.demo;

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
              Text('VIDEO FOLLOW-UP', style: AppTypography.eyebrow),
              const SizedBox(height: 8),
              Text('Visit details', style: AppTypography.screenTitle),
              const SizedBox(height: 8),
              Text(
                'Your upcoming appointment with ${visit.therapistName}.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 20),

              // Time hero card
              StaggeredEntrance(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visit.fullDateLabel.toUpperCase(),
                        style: AppTypography.eyebrowOnDark,
                      ),
                      const SizedBox(height: 8),
                      Text(visit.timeLabel, style: AppTypography.heroTime),
                      const SizedBox(height: 8),
                      Text(
                        '${visit.durationMinutes} minutes · Local time',
                        style: AppTypography.body.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              StaggeredEntrance(
                delayMs: 80,
                child: KineticCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Before the visit', style: AppTypography.sectionTitle),
                      const SizedBox(height: 8),
                      Text(
                        'Find a quiet space and check that your camera and microphone work before joining.',
                        style: AppTypography.cardBody.copyWith(fontSize: 14.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const StaggeredEntrance(
                delayMs: 140,
                child: PrivacyBanner(
                  icon: Icons.schedule_rounded,
                  title: 'Your link opens 10 minutes before',
                  body: 'You can join the call from this screen.',
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Reschedule visit',
                trailingIcon: Icons.calendar_today_outlined,
                onTap: () => Navigator.of(context).pushReplacement(
                  kineticRoute(const BookVisitScreen()),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: AnimatedPressScale(
                  onTap: () async {
                    await context.read<AppState>().cancelUpcomingVisit();
                    if (!context.mounted) return;
                    Navigator.of(context).maybePop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Cancel appointment',
                      style: AppTypography.textLink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
