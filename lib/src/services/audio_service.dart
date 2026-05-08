import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class MyVibeAudioHandler extends BaseAudioHandler with SeekHandler {
  final _player = AudioPlayer();
  final _playlist = ConcatenatedAudioSource(children: []);

  MyVibeAudioHandler() {
    _player.playbackEventStream.map(_transformEvent).listen(playbackState.add);
    _initPlaylist();
  }

  Future<void> _initPlaylist() async {
    try {
      await _player.setAudioSource(_playlist);
    } catch (e) {
      print("Error initializing playlist: $e");
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  Future<void> playUrl(String url, MediaItem item) async {
    mediaItem.add(item);
    try {
      await _player.setUrl(url);
      _player.play();
    } catch (e) {
      print("Error loading audio: $e");
    }
  }

  Future<void> addSongsToQueue(List<MediaItem> items) async {
    final sources = items.map((item) => AudioSource.uri(Uri.parse(item.id), tag: item)).toList();
    await _playlist.addAll(sources);
    queue.add(items);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}

