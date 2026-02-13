import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_service.dart';

class AccessibilitySettings {
  final bool largeText;
  final bool highContrast;
  final bool readAloud;
  final bool lowLight;
  final bool motorAssist;
  final double textScaleFactor;

  const AccessibilitySettings({
    this.largeText = false,
    this.highContrast = false,
    this.readAloud = false,
    this.lowLight = false,
    this.motorAssist = false,
    this.textScaleFactor = 1.0,
  });

  AccessibilitySettings copyWith({
    bool? largeText,
    bool? highContrast,
    bool? readAloud,
    bool? lowLight,
    bool? motorAssist,
    double? textScaleFactor,
  }) {
    return AccessibilitySettings(
      largeText: largeText ?? this.largeText,
      highContrast: highContrast ?? this.highContrast,
      readAloud: readAloud ?? this.readAloud,
      lowLight: lowLight ?? this.lowLight,
      motorAssist: motorAssist ?? this.motorAssist,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
    );
  }

  // Panic-friendly tap target size
  double get minTapTarget => motorAssist ? 64.0 : 48.0;
  
  // Stress-friendly spacing
  double get contentPadding => motorAssist ? 24.0 : 16.0;
  
  // Dynamic text scaling
  double get effectiveTextScale => largeText ? 1.4 : textScaleFactor;
}

class AccessibilityNotifier extends StateNotifier<AccessibilitySettings> {
  AccessibilityNotifier() : super(const AccessibilitySettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    final largeText = StorageService.getSetting<bool>('large_text', defaultValue: false)!;
    final highContrast = StorageService.getSetting<bool>('high_contrast', defaultValue: false)!;
    final readAloud = StorageService.getSetting<bool>('read_aloud', defaultValue: false)!;
    final lowLight = StorageService.getSetting<bool>('low_light', defaultValue: false)!;
    final motorAssist = StorageService.getSetting<bool>('motor_assist', defaultValue: false)!;
    final textScale = StorageService.getSetting<double>('text_scale_factor', defaultValue: 1.0)!;

    state = AccessibilitySettings(
      largeText: largeText,
      highContrast: highContrast,
      readAloud: readAloud,
      lowLight: lowLight,
      motorAssist: motorAssist,
      textScaleFactor: textScale,
    );
  }

  Future<void> updateSetting(String key, dynamic value) async {
    await StorageService.saveSetting(key, value);
    
    switch (key) {
      case 'large_text':
        state = state.copyWith(largeText: value as bool);
        break;
      case 'high_contrast':
        state = state.copyWith(highContrast: value as bool);
        break;
      case 'read_aloud':
        state = state.copyWith(readAloud: value as bool);
        break;
      case 'low_light':
        state = state.copyWith(lowLight: value as bool);
        break;
      case 'motor_assist':
        state = state.copyWith(motorAssist: value as bool);
        break;
      case 'text_scale_factor':
        state = state.copyWith(textScaleFactor: value as double);
        break;
    }
  }

  // Quick accessibility presets for emergency situations
  Future<void> enablePanicMode() async {
    await updateSetting('large_text', true);
    await updateSetting('high_contrast', true);
    await updateSetting('motor_assist', true);
    await updateSetting('read_aloud', true);
  }

  Future<void> enableElderlyMode() async {
    await updateSetting('large_text', true);
    await updateSetting('motor_assist', true);
    await updateSetting('text_scale_factor', 1.3);
  }
}

final accessibilityProvider = StateNotifierProvider<AccessibilityNotifier, AccessibilitySettings>(
  (ref) => AccessibilityNotifier(),
);