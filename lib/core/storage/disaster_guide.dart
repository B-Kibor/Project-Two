import 'package:hive/hive.dart';

part 'disaster_guide.g.dart';

@HiveType(typeId: 0)
class DisasterGuide extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String icon;
  
  @HiveField(3)
  final int version;
  
  @HiveField(4)
  final List<String> before;
  
  @HiveField(5)
  final List<String> during;
  
  @HiveField(6)
  final List<String> after;
  
  @HiveField(7)
  final List<String> warnings;

  DisasterGuide({
    required this.id,
    required this.title,
    required this.icon,
    required this.version,
    required this.before,
    required this.during,
    required this.after,
    required this.warnings,
  });

  factory DisasterGuide.fromJson(Map<String, dynamic> json) {
    return DisasterGuide(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String,
      version: json['version'] as int? ?? 1,
      before: List<String>.from(json['before'] as List),
      during: List<String>.from(json['during'] as List),
      after: List<String>.from(json['after'] as List),
      warnings: List<String>.from(json['warnings'] as List? ?? []),
    );
  }

  List<String> getStepsByPhase(String phase) {
    switch (phase) {
      case 'before':
        return before;
      case 'during':
        return during;
      case 'after':
        return after;
      default:
        return [];
    }
  }
}