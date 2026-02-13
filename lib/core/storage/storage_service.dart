import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'disaster_guide.dart';

class StorageService {
  static const String _disastersBoxName = 'disasters';
  static const String _settingsBoxName = 'settings';
  static const String _dataVersionKey = 'data_version';
  static const int _currentDataVersion = 1;

  static late Box<DisasterGuide> _disastersBox;
  static late Box _settingsBox;

  static Future<void> initialize() async {
    // Register Hive adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DisasterGuideAdapter());
    }

    // Open boxes
    _disastersBox = await Hive.openBox<DisasterGuide>(_disastersBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);

    // Load data if needed
    await _loadDataIfNeeded();
  }

  static Future<void> _loadDataIfNeeded() async {
    final storedVersion = _settingsBox.get(_dataVersionKey, defaultValue: 0);
    
    if (storedVersion < _currentDataVersion || _disastersBox.isEmpty) {
      await _loadDisasterGuidesFromAssets();
      await _settingsBox.put(_dataVersionKey, _currentDataVersion);
    }
  }

  static Future<void> _loadDisasterGuidesFromAssets() async {
    final disasters = ['flood', 'fire', 'earthquake', 'storm', 'power_outage', 'medical'];
    
    for (final disasterId in disasters) {
      try {
        final jsonString = await rootBundle.loadString('assets/data/disasters/$disasterId.json');
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        final guide = DisasterGuide.fromJson(jsonData);
        
        await _disastersBox.put(disasterId, guide);
      } catch (e) {
        print('Failed to load disaster guide: $disasterId - $e');
      }
    }
  }

  static DisasterGuide? getDisasterGuide(String id) {
    return _disastersBox.get(id);
  }

  static List<DisasterGuide> getAllDisasterGuides() {
    return _disastersBox.values.toList();
  }

  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  static Future<void> clearAllData() async {
    await _disastersBox.clear();
    await _settingsBox.clear();
    await _loadDataIfNeeded();
  }
}