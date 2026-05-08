import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import '../theme/app_theme.dart';
import '../providers/player_provider.dart';
import '../widgets/heartbeat_visualizer.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(currentSongProvider);
    final audioHandler = ref.watch(audioHandlerProvider);

    if (song == null) {
      return const Scaffold(body: Center(child: Text('No song playing')));
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.expand_more, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          const Spacer(),
          // Album Art
          _buildAlbumArt(song),
          const SizedBox(height: 48),
          
          // Metadata
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: AppTheme.displayMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            song.artist ?? 'Unknown Artist',
                            style: AppTheme.bodyLarge.copyWith(color: AppTheme.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        song.isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: AppTheme.neonGreen,
                        size: 28,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // Signature EKG Visualizer
          const HeartbeatVisualizer(),
          
          const Spacer(),

          // Seek Bar
          _buildSeekBar(audioHandler),
          
          // Controls
          _buildControls(ref, audioHandler),
          
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(song) {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neonGreen.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: song.albumArtUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              child: Image.network(song.albumArtUrl!, fit: BoxFit.cover),
            )
          : Center(
              child: Icon(
                Icons.music_note,
                color: AppTheme.neonGreen.withOpacity(0.5),
                size: 80,
              ),
            ),
    );
  }

  Widget _buildSeekBar(MyVibeAudioHandler handler) {
    return StreamBuilder<Duration>(
      stream: handler.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration?>(
          stream: handler.durationStream,
          builder: (context, snapshot) {
            final duration = snapshot.data ?? Duration.zero;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLG),
              child: Column(
                children: [
                  Slider(
                    value: position.inMilliseconds.toDouble(),
                    max: duration.inMilliseconds.toDouble() > 0 
                        ? duration.inMilliseconds.toDouble() 
                        : 1.0,
                    onChanged: (value) {
                      handler.seek(Duration(milliseconds: value.toInt()));
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(position), style: AppTheme.bodySmall),
                        Text(_formatDuration(duration), style: AppTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildControls(WidgetRef ref, MyVibeAudioHandler handler) {
    return StreamBuilder<bool>(
      stream: handler.playingStream,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.shuffle, color: AppTheme.inactive),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded, size: 42),
                onPressed: () {},
              ),
              GestureDetector(
                onTap: () => ref.read(playerProvider.notifier).togglePlayPause(),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppTheme.neonGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: AppTheme.background,
                    size: 42,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded, size: 42),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.repeat, color: AppTheme.inactive),
                onPressed: () {},
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
