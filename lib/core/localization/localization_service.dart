import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_service.dart';

class LocalizationService {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';
  
  Map<String, String> _strings = {};
  String _currentLanguage = _defaultLanguage;

  String get currentLanguage => _currentLanguage;

  Future<void> initialize() async {
    _currentLanguage = StorageService.getSetting<String>(_languageKey, defaultValue: _defaultLanguage)!;
    await loadLanguage(_currentLanguage);
  }

  Future<void> loadLanguage(String languageCode) async {
    try {
      final jsonString = await rootBundle.loadString('assets/lang/$languageCode.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _strings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
      _currentLanguage = languageCode;
      await StorageService.saveSetting(_languageKey, languageCode);
    } catch (e) {
      // Fallback to English if language file not found
      if (languageCode != _defaultLanguage) {
        await loadLanguage(_defaultLanguage);
      }
    }
  }

  String getString(String key) {
    return _strings[key] ?? key;
  }

  List<Map<String, String>> getSupportedLanguages() {
    return [
      {'code': 'en', 'name': 'English', 'nativeName': 'English'},
      {'code': 'es', 'name': 'Spanish', 'nativeName': 'Español'},
      {'code': 'fr', 'name': 'French', 'nativeName': 'Français'},
      {'code': 'ar', 'name': 'Arabic', 'nativeName': 'العربية'},
      {'code': 'zh', 'name': 'Chinese', 'nativeName': '中文'},
    ];
  }

  bool isRTL() {
    return ['ar', 'he', 'fa'].contains(_currentLanguage);
  }
}

class LocalizationNotifier extends StateNotifier<LocalizationService> {
  LocalizationNotifier() : super(LocalizationService()) {
    state.initialize();
  }

  Future<void> changeLanguage(String languageCode) async {
    await state.loadLanguage(languageCode);
    state = LocalizationService()..initialize();
  }
}

final localizationProvider = StateNotifierProvider<LocalizationNotifier, LocalizationService>(
  (ref) => LocalizationNotifier(),
);