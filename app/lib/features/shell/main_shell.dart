import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/bottom_nav_shell.dart';
import '../../state/app_state.dart';
import '../care/care_team_screen.dart';
import '../plan/my_plan_screen.dart';
import '../profile/profile_screen.dart';
import '../progress/progress_screen.dart';
import '../today/today_screen.dart';

/// Root tab shell using IndexedStack to preserve scroll positions and avoid
/// unnecessary rebuilds when switching between the 5 main tabs.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _tabs = <Widget>[
    TodayScreen(),
    MyPlanScreen(),
    ProgressScreen(),
    CareTeamScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.select<AppState, int>(
      (s) => s.selectedTabIndex,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: KineticBottomNav(
        selectedIndex: selectedIndex,
        onSelect: context.read<AppState>().setTab,
      ),
    );
  }
}
