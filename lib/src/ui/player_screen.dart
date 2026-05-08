import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../visualizer/heartbeat_visualizer.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../services/hive_repository.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  @override
  Widget build(BuildContext context) {
    final audioHandler = Provider.of<MyVibeAudioHandler>(context);
    final repository = Provider.of<HiveRepository>(context);
    final song = ModalRoute.of(context)!.settings.arguments as Song?;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<MediaItem?>(
        stream: audioHandler.mediaItem,
        builder: (context, mediaItemSnapshot) {
          final mediaItem = mediaItemSnapshot.data;
          final currentSong = song ?? (mediaItem != null ? _songFromMediaItem(mediaItem) : null);

          if (currentSong == null) {
            return const Center(child: Text('No song playing', style: TextStyle(color: Colors.white)));
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Album Art
                Container(
                  width: double.infinity,
                  aspectRatio: 1,
                  decoration: BoxDecoration(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.1),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                    image: DecorationImage(
                      image: NetworkImage(currentSong.albumArtUrl ?? 'https://via.placeholder.com/400'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                
                // Metadata
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentSong.title,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            currentSong.artist,
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        currentSong.isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: currentSong.isFavourite ? AppColors.accent : AppColors.textSecondary,
                        size: 32,
                      ),
                      onPressed: () async {
                        await repository.toggleFavourite(currentSong.r2Key);
                        setState(() {});
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Heartbeat Visualizer
                StreamBuilder<PlaybackState>(
                  stream: audioHandler.playbackState,
                  builder: (context, snapshot) {
                    final isPlaying = snapshot.data?.playing ?? false;
                    return SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: HeartbeatVisualizer(
                        fftData: isPlaying ? List.generate(32, (index) => 0.1 + (index % 5) * 0.05) : [],
                        isPlaying: isPlaying,
                      ),
                    );
                  }
                ),
                
                const SizedBox(height: 24),
                
                // Seek Bar
                StreamBuilder<Duration>(
                  stream: AudioService.position,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;
                    final duration = mediaItem?.duration ?? Duration.zero;
                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                            activeTrackColor: AppColors.accent,
                            inactiveTrackColor: AppColors.muted,
                            thumbColor: AppColors.accent,
                          ),
                          child: Slider(
                            value: position.inSeconds.toDouble(),
                            max: duration.inSeconds.toDouble() > 0 ? duration.inSeconds.toDouble() : 1.0,
                            onChanged: (value) {
                              audioHandler.seek(Duration(seconds: value.toInt()));
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDuration(position), style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              Text(_formatDuration(duration), style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                ),
                
                const SizedBox(height: 48),
                
                // Playback Controls
                StreamBuilder<PlaybackState>(
                  stream: audioHandler.playbackState,
                  builder: (context, snapshot) {
                    final isPlaying = snapshot.data?.playing ?? false;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shuffle, color: AppColors.textSecondary),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_previous, size: 48, color: AppColors.textPrimary),
                          onPressed: () => audioHandler.skipToPrevious(),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (isPlaying) {
                              audioHandler.pause();
                            } else {
                              audioHandler.play();
                            }
                          },
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 48,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next, size: 48, color: AppColors.textPrimary),
                          onPressed: () => audioHandler.skipToNext(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.repeat, color: AppColors.textSecondary),
                          onPressed: () {},
                        ),
                      ],
                    );
                  }
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Song _songFromMediaItem(MediaItem item) {
    return Song()
      ..title = item.title
      ..artist = item.artist ?? 'Unknown'
      ..r2Key = item.id
      ..albumArtUrl = item.artUri?.toString();
  }

  String _formatDuration(Duration duration) {
    final int min = duration.inMinutes;
    final int sec = duration.inSeconds % 60;
    return '$min:${sec.toString().padLeft(2, '0')}';
  }
}

