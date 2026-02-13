import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../shared/widgets/accessibility_button.dart';
import '../../core/storage/storage_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    final emergencyNumbers = [
      {'label': 'Emergency Services', 'number': '911'},
      {'label': 'Poison Control', 'number': '1-800-222-1222'},
      {'label': 'Red Cross', 'number': '1-800-733-2767'},
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          'Settings',
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Emergency Numbers Section
                      _SectionHeader(title: 'Emergency Numbers'),
                      ...emergencyNumbers.map((contact) => _EmergencyContactCard(
                        label: contact['label']!,
                        number: contact['number']!,
                      )),
                      
                      const SizedBox(height: 32),
                      
                      // Language Section
                      _SectionHeader(title: 'Language'),
                      Card(
                        child: ListTile(
                          leading: const Text('🌐', style: TextStyle(fontSize: 24)),
                          title: const Text('English (US)'),
                          subtitle: const Text('Default'),
                          trailing: const Text('Selected'),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // About Section
                      _SectionHeader(title: 'About'),
                      _AboutCard(
                        icon: '📱',
                        title: 'Works Offline',
                        description: 'All emergency guides are stored locally on your device',
                      ),
                      _AboutCard(
                        icon: '🔒',
                        title: 'Privacy First',
                        description: 'No data collection, no tracking, no login required',
                      ),
                      _AboutCard(
                        icon: '♿',
                        title: 'Accessible',
                        description: 'Designed for users with disabilities and emergency situations',
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Version and Actions
                      Center(
                        child: Text(
                          'Emergency Ready v1.0.0',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      ElevatedButton(
                        onPressed: () => _clearData(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        ),
                        child: const Text('Reset All Data'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const AccessibilityButton(),
          ],
        ),
      ),
    );
  }

  Future<void> _clearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data'),
        content: const Text('This will clear all cached data and reload from defaults. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data reset successfully')),
        );
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final String label;
  final String number;

  const _EmergencyContactCard({
    required this.label,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        subtitle: Text(number),
        trailing: const Icon(Icons.phone),
        onTap: () => _callNumber(number),
      ),
    );
  }

  Future<void> _callNumber(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _AboutCard extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _AboutCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}