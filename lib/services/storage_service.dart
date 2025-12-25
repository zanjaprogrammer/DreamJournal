import 'package:hive_flutter/hive_flutter.dart';
import '../models/dream_entry.dart';

class StorageService {
  static const String _boxName = 'dream_journal_box';

  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<DreamEntry>(_boxName);
    }
  }

  Box<DreamEntry> get _box => Hive.box<DreamEntry>(_boxName);

  List<DreamEntry> getDreams() {
    return _box.values.toList().cast<DreamEntry>();
  }

  Future<void> addDream(DreamEntry dream) async {
    await _box.put(dream.id, dream);
  }

  Future<void> updateDream(DreamEntry dream) async {
    // Since we use the ID as the key, put will update if it exists
    await _box.put(dream.id, dream);
  }

  Future<void> deleteDream(String id) async {
    await _box.delete(id);
  }
}
