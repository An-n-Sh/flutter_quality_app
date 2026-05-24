import 'package:hive/hive.dart';
import '../model/history_item.dart';

class HistoryService {
  static final _box = Hive.box<HistoryItem>('history');

  static Future<void> add(HistoryItem item) async {
    await _box.add(item);
  }

  static List<HistoryItem> getAll() {
    return _box.values.toList().reversed.toList();
  }

  static Future<void> clear() async {
    await _box.clear();
  }
  
  static Future<void> deleteAt(int index) async {
    await _box.deleteAt(index);
  }
}