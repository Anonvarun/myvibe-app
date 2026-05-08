import 'package:isar/isar.dart';

part 'song.g.dart';

@collection
class Song {
  Id id = Isar.autoIncrement;

  /// Unique cloud key — the filename/path in R2
  @Index(unique: true)
  late String cloudKey;

  /// Display metadata
  late String title;
  String? artist;
  String? album;
  String? albumArtUrl;

  /// Duration in milliseconds
  int durationMs = 0;

  /// File size in bytes
  int fileSize = 0;

  /// MIME type
  String mimeType = 'audio/mpeg';

  /// Favourite flag
  bool isFavourite = false;

  /// Offline download state
  bool isDownloaded = false;
  String? localPath;
  DateTime? downloadedAt;

  /// Timestamps
  DateTime createdAt = DateTime.now();
  DateTime? lastPlayedAt;

  /// Play count
  int playCount = 0;

  /// Mood IDs this song belongs to
  List<int> moodIds = [];

  /// Search helper — lowercase title + artist concatenated
  @Index(type: IndexType.value)
  String get searchKey =>
      '${title.toLowerCase()} ${(artist ?? '').toLowerCase()}';

  /// Formatted duration string (mm:ss)
  String get durationFormatted {
    final d = Duration(milliseconds: durationMs);
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Human-readable file size
  String get fileSizeFormatted {
    if (fileSize < 1024) return '${fileSize}B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
