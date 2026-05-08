import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import '../services/audio_handler.dart';
import '../services/cloud_service.dart';
import '../models/song.dart';
import '../services/db_service.dart';

/// Provider for the audio handler
final audioHandlerProvider = Provider<MyVibeAudioHandler>((ref) {
  throw UnimplementedError();
});

/// Provider for the cloud service
final cloudServiceProvider = Provider<CloudService>((ref) => CloudService());

/// State provider for the currently playing song
final currentSongProvider = StateProvider<Song?>((ref) => null);

/// Notifier to manage player state
class PlayerNotifier extends StateNotifier<AsyncValue<void>> {
  final MyVibeAudioHandler _handler;
  final CloudService _cloud;
  final Ref _ref;

  PlayerNotifier(this._handler, this._cloud, this._ref) : super(const AsyncValue.data(null));

  Future<void> playSong(Song song) async {
    state = const AsyncValue.loading();
    try {
      String url;
      if (song.isDownloaded && song.localPath != null) {
        url = song.localPath!;
      } else {
        url = await _cloud.getStreamingUrl(song.cloudKey);
      }
      
      await _handler.playSong(song, url);
      _ref.read(currentSongProvider.notifier).state = song;
      
      // Update last played in DB
      await DbService.markPlayed(song.id);
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void togglePlayPause() {
    if (_handler.player.playing) {
      _handler.pause();
    } else {
      _handler.play();
    }
  }
}

final playerProvider = StateNotifierProvider<PlayerNotifier, AsyncValue<void>>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  final cloud = ref.watch(cloudServiceProvider);
  return PlayerNotifier(handler, cloud, ref);
});
