import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kinetic_components.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';
import '../onboarding/recovery_goals_screen.dart';
import 'sign_in_screen.dart';

/// Create account with Full name, Age, Email, Phone number, Password strength,
/// Confirm password, Google Sign-Up, and security consent.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _acceptedTerms = true;
  bool _loading = false;
  bool _googleLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_nameController.text.trim().length < 2) {
      return 'Please enter your full name.';
    }
    final ageText = _ageController.text.trim();
    if (ageText.isEmpty) {
      return 'Please enter your age.';
    }
    final age = int.tryParse(ageText);
    if (age == null || age < 1 || age > 120) {
      return 'Please enter a valid age between 1 and 120.';
    }
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    if (email.isEmpty && phone.isEmpty) {
      return 'Please enter an email address or phone number.';
    }
    if (email.isNotEmpty && !email.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (phone.isNotEmpty && phone.replaceAll(RegExp(r'\D'), '').length < 7) {
      return 'Please enter a valid phone number.';
    }
    final pwd = _passwordController.text;
    if (pwd.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    if (pwd != _confirmController.text) {
      return 'Passwords do not match.';
    }
    if (!_acceptedTerms) {
      return 'Please accept the Privacy Policy to continue.';
    }
    return null;
  }

  Future<void> _submit() async {
    final validationError = _validate();
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    await context.read<AppState>().register(
          fullName: _nameController.text,
          age: int.tryParse(_ageController.text.trim()),
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushReplacement(
      kineticRoute(const RecoveryGoalsScreen()),
    );
  }

  Future<void> _googleSignUp() async {
    setState(() {
      _googleLoading = true;
      _error = null;
    });
    final ok = await context.read<AppState>().signInWithGoogle();
    if (!mounted) return;
    setState(() => _googleLoading = false);
    if (!ok) {
      setState(() => _error = context.read<AppState>().lastAuthError);
      return;
    }
    Navigator.of(context).pushReplacement(
      kineticRoute(const RecoveryGoalsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleBackButton(),
                  StatusPill(label: 'Encrypted'),
                ],
              ),
              const SizedBox(height: 18),
              StaggeredEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GET STARTED', style: AppTypography.eyebrow),
                    const SizedBox(height: 6),
                    Text('Create your account', style: AppTypography.screenTitle),
                    const SizedBox(height: 6),
                    Text(
                      'Set up your profile securely to personalize your physiotherapy plan.',
                      style: AppTypography.subtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Google Sign-Up
              GoogleAuthButton(
                label: 'Sign up with Google',
                isLoading: _googleLoading,
                onTap: _googleSignUp,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR WITH DETAILS', style: AppTypography.caption),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 14),

              if (_error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: AppTypography.cardBody.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: KineticTextField(
                      label: 'Full name',
                      controller: _nameController,
                      hintText: 'Maya Patel',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: KineticTextField(
                      label: 'Age',
                      controller: _ageController,
                      hintText: '29',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              KineticTextField(
                label: 'Email address',
                controller: _emailController,
                hintText: 'maya@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              KineticTextField(
                label: 'Phone number',
                controller: _phoneController,
                hintText: '+91 98765 43210',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              KineticTextField(
                label: 'Password',
                controller: _passwordController,
                hintText: 'Min 8 chars, A-Z, 0-9',
                obscureText: _obscure,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              PasswordStrengthBar(password: _passwordController.text),
              const SizedBox(height: 12),
              KineticTextField(
                label: 'Confirm password',
                controller: _confirmController,
                hintText: 'Re-enter your password',
                obscureText: _obscure,
              ),
              const SizedBox(height: 14),

              // Privacy consent toggle
              GestureDetector(
                onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
                child: Row(
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          setState(() => _acceptedTerms = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        'I agree to encrypted storage of my recovery details and Privacy Policy.',
                        style: AppTypography.cardBody.copyWith(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              PrimaryButton(
                label: 'Create secure account',
                isLoading: _loading,
                onTap: _submit,
              ),
              const SizedBox(height: 14),
              Center(
                child: AnimatedPressScale(
                  onTap: () => Navigator.of(context).pushReplacement(
                    kineticRoute(const SignInScreen()),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Already have an account? Sign in',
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
