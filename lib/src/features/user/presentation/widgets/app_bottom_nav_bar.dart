import 'package:flutter/material.dart';

/// ----------------------------------------------------------------------
/// Global Bottom Navigation Bar
/// ----------------------------------------------------------------------
/// This widget is used across the entire app to navigate between modules.
/// Each module will implement its own screen later.
///
/// Usage:
///
/// Scaffold(
///   bottomNavigationBar: AppBottomNavBar(
///     currentIndex: 0,
///     onTap: (index) { ... },
///   ),
/// )
///
/// The parent page manages `currentIndex` and navigation logic.
/// ----------------------------------------------------------------------
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      onTap: onTap,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.group_outlined),
          activeIcon: Icon(Icons.group),
          label: "Shared Access",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.school_outlined),
          activeIcon: Icon(Icons.school),
          label: "Cognitive",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.attach_money_outlined),
          activeIcon: Icon(Icons.attach_money),
          label: "Planning",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart),
          label: "Analysis",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notification_important_outlined),
          activeIcon: Icon(Icons.notification_important),
          label: "Alerts",
        ),
      ],
    );
  }
}
