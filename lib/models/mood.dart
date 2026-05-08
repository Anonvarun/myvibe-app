import 'package:isar/isar.dart';

part 'mood.g.dart';

@collection
class Mood {
  Id id = Isar.autoIncrement;

  /// Mood name (e.g., "Late Night Drive", "Gym Mode")
  late String name;

  /// Optional emoji for visual identity
  String emoji = '🎵';

  /// Timestamp
  DateTime createdAt = DateTime.now();

  /// Number of songs (computed at runtime, not stored)
  @ignore
  int songCount = 0;
}
