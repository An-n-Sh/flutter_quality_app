import 'package:hive/hive.dart';

part 'history_item.g.dart';

@HiveType(typeId: 0)
class HistoryItem extends HiveObject {
  @HiveField(0)
  final String imagePath;

  @HiveField(1)
  final String displayName;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final double confidence;

  @HiveField(4)
  final DateTime timestamp;

  HistoryItem({
    required this.imagePath,
    required this.displayName,
    required this.category,
    required this.confidence,
    required this.timestamp,
  });
}