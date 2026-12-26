import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/services/google_auth_service.dart';
import 'features/auth/app_lock_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/shell/main_shell.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GoogleAuthService.initialize();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const KineticPhysioApp());
}

class KineticPhysioApp extends StatelessWidget {
  const KineticPhysioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState()..bootstrap(),
      child: MaterialApp(
        title: 'kinetic.',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select<AppState, bool>(
      (s) => s.isAuthenticated,
    );
    final isLocked = context.select<AppState, bool>((s) => s.isAppLocked);

    if (!isAuthenticated) return const SignInScreen();
    if (isLocked) return const AppLockScreen();
    return const MainShell();
  }
}
