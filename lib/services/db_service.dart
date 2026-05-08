import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import '../models/mood.dart';

/// Central database service — all Isar CRUD lives here.
class DbService {
  static late Isar _isar;

  static Isar get instance => _isar;

  /// Initialize Isar database
  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [SongSchema, MoodSchema],
      directory: dir.path,
      name: 'myvibe',
    );
  }

  // ─── Songs ─────────────────────────────────────────────

  /// Get all songs, sorted by most recently added
  static Future<List<Song>> getAllSongs() async {
    return _isar.songs.where().sortByCreatedAtDesc().findAll();
  }

  /// Get recent songs (last 10 played)
  static Future<List<Song>> getRecentSongs({int limit = 10}) async {
    return _isar.songs
        .where()
        .filter()
        .lastPlayedAtIsNotNull()
        .sortByLastPlayedAtDesc()
        .limit(limit)
        .findAll();
  }

  /// Get favourite songs
  static Future<List<Song>> getFavouriteSongs() async {
    return _isar.songs
        .where()
        .filter()
        .isFavouriteEqualTo(true)
        .sortByLastPlayedAtDesc()
        .findAll();
  }

  /// Get songs for a specific mood
  static Future<List<Song>> getSongsByMood(int moodId) async {
    return _isar.songs
        .where()
        .filter()
        .moodIdsElementEqualTo(moodId)
        .findAll();
  }

  /// Get downloaded / offline songs
  static Future<List<Song>> getDownloadedSongs() async {
    return _isar.songs
        .where()
        .filter()
        .isDownloadedEqualTo(true)
        .sortByDownloadedAtDesc()
        .findAll();
  }

  /// Search songs by title or artist
  static Future<List<Song>> searchSongs(String query) async {
    if (query.isEmpty) return getAllSongs();
    final q = query.toLowerCase();
    return _isar.songs
        .where()
        .filter()
        .searchKeyContains(q)
        .findAll();
  }

  /// Get a song by its cloud key
  static Future<Song?> getSongByCloudKey(String cloudKey) async {
    return _isar.songs.where().cloudKeyEqualTo(cloudKey).findFirst();
  }

  /// Insert or update a song
  static Future<int> putSong(Song song) async {
    return _isar.writeTxn(() => _isar.songs.put(song));
  }

  /// Toggle favourite
  static Future<void> toggleFavourite(int songId) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null) {
        song.isFavourite = !song.isFavourite;
        await _isar.songs.put(song);
      }
    });
  }

  /// Mark song as played (update lastPlayedAt + playCount)
  static Future<void> markPlayed(int songId) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null) {
        song.lastPlayedAt = DateTime.now();
        song.playCount++;
        await _isar.songs.put(song);
      }
    });
  }

  /// Add mood tag to a song
  static Future<void> addMoodToSong(int songId, int moodId) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null && !song.moodIds.contains(moodId)) {
        song.moodIds = [...song.moodIds, moodId];
        await _isar.songs.put(song);
      }
    });
  }

  /// Remove mood tag from a song
  static Future<void> removeMoodFromSong(int songId, int moodId) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null) {
        song.moodIds = song.moodIds.where((id) => id != moodId).toList();
        await _isar.songs.put(song);
      }
    });
  }

  /// Mark song as downloaded
  static Future<void> markDownloaded(int songId, String localPath) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null) {
        song.isDownloaded = true;
        song.localPath = localPath;
        song.downloadedAt = DateTime.now();
        await _isar.songs.put(song);
      }
    });
  }

  /// Remove download (keep song in cloud)
  static Future<void> removeDownload(int songId) async {
    await _isar.writeTxn(() async {
      final song = await _isar.songs.get(songId);
      if (song != null) {
        song.isDownloaded = false;
        song.localPath = null;
        song.downloadedAt = null;
        await _isar.songs.put(song);
      }
    });
  }

  /// Delete a song entirely
  static Future<void> deleteSong(int songId) async {
    await _isar.writeTxn(() => _isar.songs.delete(songId));
  }

  // ─── Moods ─────────────────────────────────────────────

  /// Get all moods
  static Future<List<Mood>> getAllMoods() async {
    final moods = await _isar.moods.where().sortByCreatedAtDesc().findAll();
    // Compute song count for each mood
    for (final mood in moods) {
      final songs = await getSongsByMood(mood.id);
      mood.songCount = songs.length;
    }
    return moods;
  }

  /// Create a new mood
  static Future<int> putMood(Mood mood) async {
    return _isar.writeTxn(() => _isar.moods.put(mood));
  }

  /// Delete a mood and remove it from all songs
  static Future<void> deleteMood(int moodId) async {
    await _isar.writeTxn(() async {
      // Remove mood reference from all songs
      final songs = await _isar.songs
          .where()
          .filter()
          .moodIdsElementEqualTo(moodId)
          .findAll();
      for (final song in songs) {
        song.moodIds = song.moodIds.where((id) => id != moodId).toList();
        await _isar.songs.put(song);
      }
      await _isar.moods.delete(moodId);
    });
  }

  /// Get total song count
  static Future<int> getSongCount() async {
    return _isar.songs.count();
  }

  /// Get total storage used by downloaded songs
  static Future<int> getDownloadedStorageBytes() async {
    final songs = await getDownloadedSongs();
    return songs.fold<int>(0, (sum, s) => sum + s.fileSize);
  }
}
