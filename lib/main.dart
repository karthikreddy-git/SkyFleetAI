import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/tracking_screen.dart';
import 'screens/copilot_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';
import 'providers/location_provider.dart';
import 'providers/location_config.dart';

void main() {
  runApp(const SkyFleetApp());
}

class SkyFleetApp extends StatelessWidget {
  const SkyFleetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkyFleet AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData,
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
  late final LocationProvider _locationProvider;

  @override
  void initState() {
    super.initState();
    _locationProvider = LocationConfig.getProvider();
    _locationProvider.initialize().then((_) {
      _locationProvider.startTracking();
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentIndex) {
      case 4:
        return ProfileScreen(
          selectedTab: _currentIndex,
          onTabSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
      case 3:
        return AlertsScreen(
          selectedTab: _currentIndex,
          onTabSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
      case 2:
        return CopilotScreen(
          selectedTab: _currentIndex,
          onTabSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
      case 1:
        return TrackingScreen(
          selectedTab: _currentIndex,
          onTabSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
      case 0:
      default:
        return DashboardScreen(
          selectedTab: _currentIndex,
          onTabSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
    }
  }
}
