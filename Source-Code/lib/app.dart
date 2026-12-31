import 'package:material_ui/material_ui.dart';

import 'screens/animals_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/operations_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/volunteers_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  int _operationsTab = 0;

  void _openOperations(int tab) {
    setState(() {
      _operationsTab = tab;
      _selectedIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onOpenAnimals: () => setState(() => _selectedIndex = 1),
        onOpenMedical: () => setState(() => _selectedIndex = 1),
        onOpenVolunteers: () => setState(() => _selectedIndex = 2),
        onOpenDonations: () => _openOperations(0),
        onOpenAdoptions: () => _openOperations(1),
      ),
      const AnimalsScreen(),
      const VolunteersScreen(),
      OperationsScreen(key: ValueKey(_operationsTab), initialTab: _operationsTab),
      const ReportsScreen(),
    ];

    return MaterialApp(
      title: 'Animal Shelter Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.pets_outlined), selectedIcon: Icon(Icons.pets), label: 'Animals'),
            NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Volunteers'),
            NavigationDestination(icon: Icon(Icons.volunteer_activism_outlined), selectedIcon: Icon(Icons.volunteer_activism), label: 'Operations'),
            NavigationDestination(icon: Icon(Icons.assessment_outlined), selectedIcon: Icon(Icons.assessment), label: 'Reports'),
          ],
        ),
      ),
    );
  }
}
