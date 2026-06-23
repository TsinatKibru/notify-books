import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_handler.dart';
import 'features/home/home_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/history/history_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/manual_entry/manual_entry_sheet.dart';

// Global navigation key to allow navigation from anywhere
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

// Provider for tab navigation
final tabNavigationProvider = StateProvider<int>((ref) => 0);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification handler (simplified approach)
  await NotificationHandler.initialize();
  print('Notification handler initialized');

  runApp(
    const ProviderScope(
      child: NotifiBooksApp(),
    ),
  );
}

class NotifiBooksApp extends StatelessWidget {
  const NotifiBooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NotifiBooks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigator(),
    );
  }
}

class MainNavigator extends ConsumerStatefulWidget {
  const MainNavigator({super.key});

  @override
  ConsumerState<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends ConsumerState<MainNavigator> {
  final List<Widget> _screens = const [
    HomeScreen(),
    AnalyticsScreen(),
    HomeScreen(), // Placeholder for scan (will show manual entry)
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(tabNavigationProvider);

    // Handle scan button (middle button) - show manual entry sheet
    ref.listen(tabNavigationProvider, (previous, next) {
      if (next == 2) {
        // Show manual entry sheet
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const ManualEntrySheet(),
        ).then((_) {
          // After closing, go back to home tab
          ref.read(tabNavigationProvider.notifier).state = previous ?? 0;
        });
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.colorSurface,
      body: IndexedStack(
        index: currentIndex == 2 ? 0 : currentIndex, // Show home if scan selected
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            ref.read(tabNavigationProvider.notifier).state = index;
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppTheme.colorPrimary,
          unselectedItemColor: AppTheme.textSecondary,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner),
              label: 'Scan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
