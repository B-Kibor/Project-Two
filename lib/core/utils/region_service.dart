import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_service.dart';

enum RegionType { coastal, urban, rural, unknown }

class RegionSettings {
  final RegionType regionType;
  final List<String> priorityDisasters;
  final Map<String, String> localEmergencyNumbers;
  final List<String> specificRisks;

  const RegionSettings({
    this.regionType = RegionType.unknown,
    this.priorityDisasters = const [],
    this.localEmergencyNumbers = const {},
    this.specificRisks = const [],
  });

  RegionSettings copyWith({
    RegionType? regionType,
    List<String>? priorityDisasters,
    Map<String, String>? localEmergencyNumbers,
    List<String>? specificRisks,
  }) {
    return RegionSettings(
      regionType: regionType ?? this.regionType,
      priorityDisasters: priorityDisasters ?? this.priorityDisasters,
      localEmergencyNumbers: localEmergencyNumbers ?? this.localEmergencyNumbers,
      specificRisks: specificRisks ?? this.specificRisks,
    );
  }
}

class RegionService {
  static const String _regionKey = 'selected_region';

  static RegionSettings getRegionSettings(RegionType regionType) {
    switch (regionType) {
      case RegionType.coastal:
        return const RegionSettings(
          regionType: RegionType.coastal,
          priorityDisasters: ['flood', 'storm', 'fire'],
          localEmergencyNumbers: {
            'Hurricane Center': '1-305-229-4404',
            'Coast Guard': '1-800-368-5647',
          },
          specificRisks: [
            'Hurricane and tropical storm surge',
            'Coastal flooding and erosion',
            'Salt water contamination',
            'Evacuation route congestion',
          ],
        );
      
      case RegionType.urban:
        return const RegionSettings(
          regionType: RegionType.urban,
          priorityDisasters: ['fire', 'power_outage', 'medical'],
          localEmergencyNumbers: {
            'City Emergency': '311',
            'Building Management': 'Contact your building manager',
          },
          specificRisks: [
            'High-rise building evacuations',
            'Traffic congestion during emergencies',
            'Air quality issues',
            'Infrastructure overload',
          ],
        );
      
      case RegionType.rural:
        return const RegionSettings(
          regionType: RegionType.rural,
          priorityDisasters: ['fire', 'storm', 'power_outage'],
          localEmergencyNumbers: {
            'County Sheriff': 'Contact local sheriff department',
            'Volunteer Fire': 'Contact local volunteer fire department',
          },
          specificRisks: [
            'Limited emergency services response time',
            'Wildfire spread in dry conditions',
            'Isolation during severe weather',
            'Well water contamination',
          ],
        );
      
      case RegionType.unknown:
      default:
        return const RegionSettings(
          regionType: RegionType.unknown,
          priorityDisasters: ['flood', 'fire', 'earthquake', 'storm', 'power_outage', 'medical'],
          localEmergencyNumbers: {
            'Emergency Services': '911',
            'Poison Control': '1-800-222-1222',
          },
          specificRisks: [],
        );
    }
  }
}

class RegionNotifier extends StateNotifier<RegionSettings> {
  RegionNotifier() : super(const RegionSettings()) {
    _loadRegionSettings();
  }

  void _loadRegionSettings() {
    final regionIndex = StorageService.getSetting<int>('region_type', defaultValue: 0)!;
    final regionType = RegionType.values[regionIndex];
    state = RegionService.getRegionSettings(regionType);
  }

  Future<void> setRegion(RegionType regionType) async {
    await StorageService.saveSetting('region_type', regionType.index);
    state = RegionService.getRegionSettings(regionType);
  }

  List<String> getOrderedDisasters() {
    // Return priority disasters first, then others
    final allDisasters = ['flood', 'fire', 'earthquake', 'storm', 'power_outage', 'medical'];
    final prioritySet = state.priorityDisasters.toSet();
    final otherDisasters = allDisasters.where((d) => !prioritySet.contains(d)).toList();
    
    return [...state.priorityDisasters, ...otherDisasters];
  }
}

final regionProvider = StateNotifierProvider<RegionNotifier, RegionSettings>(
  (ref) => RegionNotifier(),
);