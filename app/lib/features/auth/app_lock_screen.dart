import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../state/app_state.dart';

/// 4-digit App Lock Passcode screen for extra mobile health-data security.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String _pin = '';
  bool _error = false;

  void _pressDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _error = false;
      _pin += digit;
    });
    if (_pin.length == 4) {
      final unlocked = context.read<AppState>().unlockWithPin(_pin);
      if (!unlocked) {
        setState(() {
          _error = true;
          _pin = '';
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _error = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.lime,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              Text('Enter passcode', style: AppTypography.screenTitle),
              const SizedBox(height: 8),
              Text(
                _error
                    ? 'Incorrect PIN. Please try again.'
                    : 'Unlock your private recovery space',
                style: AppTypography.subtitle.copyWith(
                  color: _error ? AppColors.danger : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: _error ? AppColors.danger : AppColors.primary,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const Spacer(),
              _KeypadGrid(onDigit: _pressDigit, onBackspace: _backspace),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => context.read<AppState>().signOut(),
                child: Text('Sign out instead', style: AppTypography.textLink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeypadGrid extends StatelessWidget {
  const _KeypadGrid({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) return const SizedBox(width: 72, height: 72);
              if (key == 'del') {
                return SizedBox(
                  width: 72,
                  height: 72,
                  child: IconButton(
                    onPressed: onBackspace,
                    icon: const Icon(
                      Icons.backspace_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                );
              }
              return AnimatedPressScale(
                scaleDown: 0.9,
                onTap: () => onDigit(key),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  alignment: Alignment.center,
                  child: Text(key, style: AppTypography.statValue),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
