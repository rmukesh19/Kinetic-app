import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';
import 'book_visit_screen.dart';
import 'messages_screen.dart';
import 'visit_details_screen.dart';

/// Screen 11 · Care team
class CareTeamScreen extends StatelessWidget {
  const CareTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visit = context.select<AppState, VisitAppointment?>(
      (s) => s.upcomingVisit,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CONNECTED CARE', style: AppTypography.eyebrow),
            const SizedBox(height: 6),
            Text('Your care team', style: AppTypography.screenTitle),
            const SizedBox(height: 8),
            Text(
              'Book a visit or send a message to your physiotherapist.',
              style: AppTypography.subtitle,
            ),
            const SizedBox(height: 20),

            // Therapist profile card
            StaggeredEntrance(
              child: KineticCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/images/therapist_priya.jpg',
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Priya Mehta, PT',
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Orthopedic physiotherapist',
                                style: AppTypography.cardBody,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AnimatedPressScale(
                      onTap: () => Navigator.of(context).push(
                        kineticRoute(const MessagesScreen()),
                      ),
                      child: Container(
                        height: 48,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Send a message',
                              style: AppTypography.button.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Upcoming video visit card
            if (visit != null)
              StaggeredEntrance(
                delayMs: 80,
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
                      Text(
                        'UPCOMING VIDEO VISIT',
                        style: AppTypography.eyebrowOnDark,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${visit.dateLabel} · ${visit.timeLabel}',
                        style: AppTypography.heroCardTitle.copyWith(fontSize: 25),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${visit.durationMinutes} min  ·  Follow-up with Priya',
                        style: AppTypography.body.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                      const SizedBox(height: 18),
                      LimeButton(
                        label: 'View visit details',
                        trailingIcon: Icons.videocam_outlined,
                        onTap: () => Navigator.of(context).push(
                          kineticRoute(const VisitDetailsScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Book another visit
            StaggeredEntrance(
              delayMs: 140,
              child: KineticCard(
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const BookVisitScreen()),
                ),
                child: const Row(
                  children: [
                    IconBadge(
                      icon: Icons.calendar_today_outlined,
                      backgroundColor: AppColors.lavender,
                      iconColor: AppColors.lavenderIcon,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Book another visit',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Find a time that works for you',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.primary),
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
