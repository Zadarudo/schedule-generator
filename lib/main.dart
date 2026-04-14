import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/tasks_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const ScheduleGeneratorApp(),
    ),
  );
}

class ScheduleGeneratorApp extends StatelessWidget {
  const ScheduleGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Schedule Generator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _switchToSchedule() {
    setState(() => _currentIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      TasksScreen(onNavigateToSchedule: _switchToSchedule),
      const ScheduleScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFEEEEEE), width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: const Color(0xFF888888),
          selectedLabelStyle:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: _NavIcon(
                icon: Icons.checklist_rounded,
                isActive: _currentIndex == 0,
              ),
              label: 'Tasks',
            ),
            BottomNavigationBarItem(
              icon: _NavIcon(
                icon: Icons.calendar_today_rounded,
                isActive: _currentIndex == 1,
                badge: context.watch<AppState>().isGenerating,
              ),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: _NavIcon(
                icon: Icons.settings_outlined,
                isActive: _currentIndex == 2,
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final bool badge;

  const _NavIcon({
    required this.icon,
    required this.isActive,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon,
            size: 22,
            color: isActive ? AppTheme.primary : const Color(0xFF888888)),
        if (badge)
          Positioned(
            top: -2,
            right: -4,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppTheme.highPriority,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}