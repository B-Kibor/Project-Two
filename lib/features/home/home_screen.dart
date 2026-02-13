import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/accessibility/accessibility_provider.dart';
import '../../shared/widgets/accessibility_button.dart';
import '../disaster_guides/disaster_guide_screen.dart';
import '../emergency_tools/emergency_tools_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    final disasters = [
      {'id': 'flood', 'icon': '🌊', 'name': 'Flood'},
      {'id': 'fire', 'icon': '🔥', 'name': 'Fire'},
      {'id': 'earthquake', 'icon': '🌍', 'name': 'Earthquake'},
      {'id': 'storm', 'icon': '⛈️', 'name': 'Storm'},
      {'id': 'power_outage', 'icon': '⚡', 'name': 'Power Outage'},
      {'id': 'medical', 'icon': '🩺', 'name': 'Medical Emergency'},
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Text(
                        'Emergency Ready',
                        style: theme.textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Works offline. Stay safe.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                // Disaster Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1,
                      ),
                      itemCount: disasters.length,
                      itemBuilder: (context, index) {
                        final disaster = disasters[index];
                        return _DisasterButton(
                          icon: disaster['icon']!,
                          name: disaster['name']!,
                          onTap: () => _navigateToDisasterGuide(context, disaster['id']!),
                        );
                      },
                    ),
                  ),
                ),
                
                // Bottom Navigation
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _BottomNavButton(
                        icon: '🧰',
                        label: 'Emergency Tools',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EmergencyToolsScreen()),
                        ),
                      ),
                      _BottomNavButton(
                        icon: '⚙️',
                        label: 'Settings',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // Floating Accessibility Button
            const AccessibilityButton(),
          ],
        ),
      ),
    );
  }

  void _navigateToDisasterGuide(BuildContext context, String disasterId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DisasterGuideScreen(disasterId: disasterId),
      ),
    );
  }
}

class _DisasterButton extends StatelessWidget {
  final String icon;
  final String name;
  final VoidCallback onTap;

  const _DisasterButton({
    required this.icon,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                icon,
                style: TextStyle(fontSize: theme.textTheme.headlineLarge!.fontSize),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _BottomNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              icon,
              style: TextStyle(fontSize: theme.textTheme.headlineSmall!.fontSize),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}