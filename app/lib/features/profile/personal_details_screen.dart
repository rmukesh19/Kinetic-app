import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../state/app_state.dart';

/// Edit personal details: Full name, Age, Email, Phone, Focus area, Emergency contact.
class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emergencyController;
  late String _bodyArea;

  static const _areas = [
    'Right knee',
    'Left knee',
    'Lower back',
    'Neck & shoulders',
    'Hip',
    'Ankle',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user;
    _nameController = TextEditingController(text: user.fullName);
    _ageController =
        TextEditingController(text: user.age != null ? '${user.age}' : '');
    _emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phone);
    _emergencyController = TextEditingController(text: user.emergencyContact);
    _bodyArea = user.bodyArea;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AppState>().updateProfileDetails(
          fullName: _nameController.text,
          age: int.tryParse(_ageController.text.trim()),
          email: _emailController.text,
          phone: _phoneController.text,
          bodyArea: _bodyArea,
          emergencyContact: _emergencyController.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Personal details saved.',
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
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YOUR ACCOUNT', style: AppTypography.eyebrow),
                      const SizedBox(height: 6),
                      Text('Personal details', style: AppTypography.screenTitle),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            flex: 7,
                            child: KineticTextField(
                              label: 'Full name',
                              controller: _nameController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: KineticTextField(
                              label: 'Age',
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      KineticTextField(
                        label: 'Email address',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      KineticTextField(
                        label: 'Phone number',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      KineticTextField(
                        label: 'Emergency contact',
                        controller: _emergencyController,
                        hintText: 'Name · Phone number',
                      ),
                      const SizedBox(height: 18),
                      Text('Primary focus area', style: AppTypography.inputLabel),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _areas.map((area) {
                          final selected = area == _bodyArea;
                          return GestureDetector(
                            onTap: () => setState(() => _bodyArea = area),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.sageTint,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                area,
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
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Save changes',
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
