import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:torch_light/torch_light.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../shared/widgets/accessibility_button.dart';

class EmergencyToolsScreen extends ConsumerStatefulWidget {
  const EmergencyToolsScreen({super.key});

  @override
  ConsumerState<EmergencyToolsScreen> createState() => _EmergencyToolsScreenState();
}

class _EmergencyToolsScreenState extends ConsumerState<EmergencyToolsScreen> {
  bool _flashlightOn = false;
  bool _sosActive = false;
  AudioPlayer? _audioPlayer;

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlashlight() async {
    try {
      if (_flashlightOn) {
        await TorchLight.disableTorch();
      } else {
        await TorchLight.enableTorch();
      }
      setState(() {
        _flashlightOn = !_flashlightOn;
      });
    } catch (e) {
      _showError('Could not control flashlight');
    }
  }

  Future<void> _toggleSOS() async {
    if (_sosActive) {
      await _audioPlayer?.stop();
      setState(() {
        _sosActive = false;
      });
    } else {
      try {
        _audioPlayer = AudioPlayer();
        await _audioPlayer?.setReleaseMode(ReleaseMode.loop);
        // Using a simple beep pattern - in production, use actual SOS audio file
        await _audioPlayer?.play(AssetSource('audio/sos_beep.mp3'));
        setState(() {
          _sosActive = true;
        });
      } catch (e) {
        _showError('Could not start SOS alarm');
      }
    }
  }

  Future<void> _callEmergency() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Call'),
        content: const Text('Call emergency services?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Call 911'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final uri = Uri.parse('tel:911');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }

  Future<void> _shareLocation() async {
    // In production, get actual location and format message
    const message = 'Emergency! I need help. Please send assistance.';
    final uri = Uri.parse('sms:?body=${Uri.encodeComponent(message)}');
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showError('Could not open messaging app');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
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
                          'Emergency Tools',
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                
                // Tools Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Expanded(
                          child: _EmergencyToolButton(
                            icon: '🔦',
                            title: 'Flashlight',
                            status: _flashlightOn ? 'ON' : 'OFF',
                            isActive: _flashlightOn,
                            onTap: _toggleFlashlight,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _EmergencyToolButton(
                            icon: '📢',
                            title: 'SOS Alarm',
                            status: _sosActive ? 'ACTIVE' : 'TAP TO START',
                            isActive: _sosActive,
                            onTap: _toggleSOS,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _EmergencyToolButton(
                            icon: '📞',
                            title: 'Emergency Call',
                            status: '911',
                            isActive: false,
                            onTap: _callEmergency,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _EmergencyToolButton(
                            icon: '📍',
                            title: 'Share Location',
                            status: 'SMS',
                            isActive: false,
                            onTap: _shareLocation,
                          ),
                        ),
                      ],
                    ),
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
}

class _EmergencyToolButton extends StatelessWidget {
  final String icon;
  final String title;
  final String status;
  final bool isActive;
  final VoidCallback onTap;

  const _EmergencyToolButton({
    required this.icon,
    required this.title,
    required this.status,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      color: isActive ? theme.colorScheme.primary : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                icon,
                style: TextStyle(fontSize: theme.textTheme.headlineLarge!.fontSize),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: isActive ? theme.colorScheme.onPrimary : null,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                status,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isActive 
                      ? theme.colorScheme.onPrimary.withOpacity(0.8)
                      : theme.colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}