import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../data/models/app_models.dart';
import '../../state/app_state.dart';

/// Screen 16 · Reminders
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late ReminderSettings _draft;

  @override
  void initState() {
    super.initState();
    _draft = context.read<AppState>().reminders;
  }

  Future<void> _save() async {
    await context.read<AppState>().updateReminders(_draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder preferences saved.',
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
              const CircleBackButton(),
              const SizedBox(height: 22),
              Text('PREFERENCES', style: AppTypography.eyebrow),
              const SizedBox(height: 8),
              Text('Reminders', style: AppTypography.screenTitle),
              const SizedBox(height: 8),
              Text(
                'Choose what Kinetic reminds you about and when.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 20),

              StaggeredEntrance(
                child: _ReminderRow(
                  icon: Icons.receipt_long_outlined,
                  title: 'Exercise sessions',
                  subtitle: _draft.exerciseSchedule,
                  value: _draft.exerciseSessions,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(exerciseSessions: v)),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                delayMs: 60,
                child: _ReminderRow(
                  icon: Icons.show_chart_rounded,
                  title: 'Daily check-in',
                  subtitle: _draft.dailyCheckInSchedule,
                  value: _draft.dailyCheckIn,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(dailyCheckIn: v)),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                delayMs: 120,
                child: _ReminderRow(
                  icon: Icons.calendar_today_outlined,
                  title: 'Appointments',
                  subtitle: _draft.appointmentsSchedule,
                  value: _draft.appointments,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(appointments: v)),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                delayMs: 180,
                child: KineticCard(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quiet hours', style: AppTypography.sectionTitle),
                        const SizedBox(height: 6),
                        Text(_draft.quietHours, style: AppTypography.cardBody),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Save preferences',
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

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return KineticCard(
      child: Row(
        children: [
          IconBadge(icon: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.cardBody),
              ],
            ),
          ),
          KineticToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
