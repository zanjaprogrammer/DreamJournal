import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'dream_entry.g.dart';

@HiveType(typeId: 0)
class DreamEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  List<String> tags;

  @HiveField(5, defaultValue: false)
  bool isLucid;

  DreamEntry({
    String? id,
    required this.title,
    required this.description,
    required this.date,
    this.tags = const [],
    this.isLucid = false,
  }) : id = id ?? const Uuid().v4();
}
