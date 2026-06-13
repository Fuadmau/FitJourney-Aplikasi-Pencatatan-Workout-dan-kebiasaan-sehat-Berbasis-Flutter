import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import '../../providers/app_providers.dart';
import '../dashboard/dashboard_screen.dart';
import '../workout/workout_screen.dart';
import '../habit/habit_screen.dart';
import '../progress/progress_screen.dart';
import '../stats/stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<Widget> _screens = [
    const DashboardScreen(),
    const WorkoutScreen(),
    const HabitScreen(),
    const ProgressScreen(),
    const StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = app.darkMode;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: app.currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: app.currentIndex,
        height: 60,
        color: isDark ? const Color(0xFF1C1F2E) : Colors.white,
        backgroundColor: Colors.transparent,
        buttonBackgroundColor: const Color(0xFF00C896),
        animationDuration: const Duration(milliseconds: 300),
        items: const [
          Icon(Icons.home_rounded, size: 26, color: Colors.white),
          Icon(Icons.fitness_center, size: 26, color: Colors.white),
          Icon(Icons.check_circle_outline, size: 26, color: Colors.white),
          Icon(Icons.show_chart, size: 26, color: Colors.white),
          Icon(Icons.bar_chart_rounded, size: 26, color: Colors.white),
        ],
        onTap: (i) => app.setIndex(i),
      ),
    );
  }
}
