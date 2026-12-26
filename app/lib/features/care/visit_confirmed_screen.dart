import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';

/// Screen 13 · Visit confirmed
class VisitConfirmedScreen extends StatefulWidget {
  const VisitConfirmedScreen({super.key, required this.visit});

  final VisitAppointment visit;

  @override
  State<VisitConfirmedScreen> createState() => _VisitConfirmedScreenState();
}

class _VisitConfirmedScreenState extends State<VisitConfirmedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: CircleBackButton(),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _controller,
                        curve: Curves.elasticOut,
                      ),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.lime,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('BOOKING CONFIRMED', style: AppTypography.eyebrowOnDark),
                    const SizedBox(height: 8),
                    Text(
                      'You’re all set.',
                      style: AppTypography.heroCardTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              KineticCard(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.visit.type,
                        style: AppTypography.sectionTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.visit.fullDateLabel} · ${widget.visit.timeLabel}',
                        style: AppTypography.cardTitle.copyWith(fontSize: 15.5),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.visit.durationMinutes} minutes with ${widget.visit.therapistName}',
                        style: AppTypography.cardBody,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const PrivacyBanner(
                icon: Icons.notifications_none_rounded,
                title: 'I’ll remind you before the visit',
                body: 'Open Care to find your video link when it’s time.',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Back to Care',
                onTap: () {
                  context.read<AppState>().setTab(3);
                  Navigator.of(context).pushAndRemoveUntil(
                    kineticRoute(const MainShell()),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 14),
              AnimatedPressScale(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Added to your calendar.',
                        style: AppTypography.body.copyWith(color: Colors.white),
                      ),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('Add to calendar', style: AppTypography.textLink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
