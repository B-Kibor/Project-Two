import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/home/home_screen.dart';
import 'features/disaster_guides/disaster_guide_screen.dart';
import 'features/emergency_tools/emergency_tools_screen.dart';
import 'features/settings/settings_screen.dart';
import 'shared/themes/app_theme.dart';
import 'core/accessibility/accessibility_provider.dart';

class EmergencyReadyApp extends ConsumerWidget {
  const EmergencyReadyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessibilitySettings = ref.watch(accessibilityProvider);
    
    return MaterialApp(
      title: 'Emergency Ready',
      theme: AppTheme.getTheme(accessibilitySettings),
      home: const HomeScreen(),
      routes: {
        '/disaster-guide': (context) => const DisasterGuideScreen(),
        '/emergency-tools': (context) => const EmergencyToolsScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}