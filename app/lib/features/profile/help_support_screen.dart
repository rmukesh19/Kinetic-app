import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../care/messages_screen.dart';

/// Help & Support screen with FAQ accordion and safety red-flag guidance.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      q: 'What if an exercise causes sharp pain?',
      a: 'Stop immediately and skip the movement. Send Priya a note in Messages so she can adjust your sets or substitute a gentler exercise.',
    ),
    (
      q: 'How often should I do my daily check-in?',
      a: 'Logging discomfort once a day after walking or exercises gives your care team the clearest recovery trend.',
    ),
    (
      q: 'How is my health information protected?',
      a: 'All sessions use encrypted tokens, rate-limit protection, and optional 4-digit App Lock PIN & 2FA.',
    ),
  ];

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
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SUPPORT', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      Text('Help and support', style: AppTypography.screenTitle),
                      const SizedBox(height: 8),
                      Text(
                        'Quick answers, safety guidance, and direct care-team help.',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 18),
                      const PrivacyBanner(
                        icon: Icons.warning_amber_rounded,
                        title: 'When to seek urgent care',
                        body:
                            'If you experience sudden swelling, numbness, locking of the joint, or fever, contact a physician immediately.',
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Frequently asked questions',
                        style: AppTypography.sectionTitle,
                      ),
                      const SizedBox(height: 12),
                      ..._faqs.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: KineticCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding:
                                  const EdgeInsets.only(bottom: 12),
                              shape: const Border(),
                              title: Text(
                                item.q,
                                style: AppTypography.cardTitle,
                              ),
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    item.a,
                                    style: AppTypography.cardBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Message Priya Mehta, PT',
                trailingIcon: Icons.chat_bubble_outline_rounded,
                onTap: () => Navigator.of(context).push(
                  kineticRoute(const MessagesScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
