import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/accessibility/accessibility_provider.dart';
import '../../core/localization/localization_service.dart';

class AccessibilityButton extends ConsumerWidget {
  const AccessibilityButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = ref.watch(localizationProvider);
    
    return Positioned(
      top: 16,
      right: localization.isRTL() ? null : 16,
      left: localization.isRTL() ? 16 : null,
      child: FloatingActionButton(
        mini: true,
        onPressed: () => _showAccessibilityModal(context, ref),
        child: const Text('♿', style: TextStyle(fontSize: 20)),
      ),
    );
  }

  void _showAccessibilityModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _AccessibilityModal(ref: ref),
    );
  }
}

class _AccessibilityModal extends StatelessWidget {
  final WidgetRef ref;

  const _AccessibilityModal({required this.ref});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(accessibilityProvider);
    final localization = ref.watch(localizationProvider);
    
    final options = [
      {
        'key': 'large_text', 
        'icon': '🔠', 
        'label': localization.getString('accessibility_large_text'), 
        'value': settings.largeText
      },
      {
        'key': 'high_contrast', 
        'icon': '🎨', 
        'label': localization.getString('accessibility_high_contrast'), 
        'value': settings.highContrast
      },
      {
        'key': 'read_aloud', 
        'icon': '🔊', 
        'label': localization.getString('accessibility_read_aloud'), 
        'value': settings.readAloud
      },
      {
        'key': 'low_light', 
        'icon': '🌙', 
        'label': localization.getString('accessibility_low_light'), 
        'value': settings.lowLight
      },
      {
        'key': 'motor_assist', 
        'icon': '👆', 
        'label': 'Motor Assistance', 
        'value': settings.motorAssist
      },
    ];

    return Directionality(
      textDirection: localization.isRTL() ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.all(settings.contentPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localization.getString('accessibility_title'),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            ...options.map((option) => _AccessibilityOption(
              icon: option['icon'] as String,
              label: option['label'] as String,
              value: option['value'] as bool,
              minHeight: settings.minTapTarget,
              onChanged: (value) => ref.read(accessibilityProvider.notifier)
                  .updateSetting(option['key'] as String, value),
            )),
            const SizedBox(height: 16),
            
            // Quick presets for emergency situations
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ref.read(accessibilityProvider.notifier).enablePanicMode(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      minimumSize: Size(0, settings.minTapTarget),
                    ),
                    child: const Text('Panic Mode'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ref.read(accessibilityProvider.notifier).enableElderlyMode(),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(0, settings.minTapTarget),
                    ),
                    child: const Text('Elderly Mode'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, settings.minTapTarget),
              ),
              child: Text(localization.getString('accessibility_close')),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccessibilityOption extends StatelessWidget {
  final String icon;
  final String label;
  final bool value;
  final double minHeight;
  final ValueChanged<bool> onChanged;

  const _AccessibilityOption({
    required this.icon,
    required this.label,
    required this.value,
    required this.minHeight,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        child: SwitchListTile(
          title: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label, 
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}