import 'package:hive_flutter/hive_flutter.dart';
import '../models/song.dart';
import '../models/mood.dart';

class HiveRepository {
  static const String songBoxName = 'songs';
  static const String moodBoxName = 'moods';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SongAdapter());
    Hive.registerAdapter(MoodAdapter());
    
    await Hive.openBox<Song>(songBoxName);
    await Hive.openBox<Mood>(moodBoxName);
  }

  Box<Song> get _songBox => Hive.box<Song>(songBoxName);
  Box<Mood> get _moodBox => Hive.box<Mood>(moodBoxName);

  // Song operations
  Future<void> saveSong(Song song) async {
    await _songBox.put(song.r2Key, song);
  }

  Future<List<Song>> getAllSongs() async {
    return _songBox.values.toList();
  }

  Future<List<Song>> getRecentSongs({int limit = 10}) async {
    final songs = _songBox.values.toList();
    songs.sort((a, b) => (b.addedAt ?? DateTime(0)).compareTo(a.addedAt ?? DateTime(0)));
    return songs.take(limit).toList();
  }

  Future<List<Song>> getFavouriteSongs() async {
    return _songBox.values.where((song) => song.isFavourite).toList();
  }

  Future<void> toggleFavourite(String r2Key) async {
    final song = _songBox.get(r2Key);
    if (song != null) {
      song.isFavourite = !song.isFavourite;
      await song.save();
    }
  }

  // Mood operations
  Future<void> saveMood(Mood mood) async {
    await _moodBox.put(mood.name, mood);
  }

  Future<List<Mood>> getAllMoods() async {
    return _moodBox.values.toList();
  }

  Future<List<Song>> getSongsByMood(String moodName) async {
    return _songBox.values.where((song) => song.moods.contains(moodName)).toList();
  }
}
