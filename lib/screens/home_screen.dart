import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/db_service.dart';
import '../models/song.dart';
import '../models/mood.dart';
import '../providers/player_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<Song> _recentSongs = [];
  List<Song> _favourites = [];
  List<Mood> _moods = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final recent = await DbService.getRecentSongs();
    final favs = await DbService.getFavouriteSongs();
    final moods = await DbService.getAllMoods();
    
    if (mounted) {
      setState(() {
        _recentSongs = recent;
        _favourites = favs;
        _moods = moods;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: AppTheme.neonGreen,
          backgroundColor: AppTheme.surface,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMoodFilters(),
                      const SizedBox(height: AppTheme.spacingLG),
                      _buildSectionHeader('Recent Vibes'),
                      _buildRecentSongs(),
                      const SizedBox(height: AppTheme.spacingLG),
                      _buildSectionHeader('Your Favourites'),
                      _buildFavouritesGrid(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      title: Text('MYVIBE', style: AppTheme.displayMedium.copyWith(color: AppTheme.neonGreen)),
      actions: [
        IconButton(
          onPressed: () {}, // Search handled by Library screen mostly
          icon: const Icon(Icons.search),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMD, vertical: AppTheme.spacingSM),
      child: Text(title, style: AppTheme.titleLarge),
    );
  }

  Widget _buildMoodFilters() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMD),
        scrollDirection: Axis.horizontal,
        itemCount: _moods.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return FilterChip(
              label: const Text('All'),
              selected: true,
              onSelected: (_) {},
            );
          }
          final mood = _moods[index - 1];
          return FilterChip(
            label: Text('${mood.emoji} ${mood.name}'),
            selected: false,
            onSelected: (_) {},
          );
        },
      ),
    );
  }

  Widget _buildRecentSongs() {
    if (_recentSongs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingMD),
        child: Text('No recent songs yet.', style: TextStyle(color: AppTheme.inactive)),
      );
    }
    return SizedBox(
      height: 200,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMD, vertical: AppTheme.spacingSM),
        scrollDirection: Axis.horizontal,
        itemCount: _recentSongs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final song = _recentSongs[index];
          return GestureDetector(
            onTap: () => ref.read(playerProvider.notifier).playSong(song),
            child: SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: song.albumArtUrl != null 
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          child: Image.network(song.albumArtUrl!, fit: BoxFit.cover),
                        )
                      : Center(child: Icon(Icons.music_note, color: AppTheme.neonGreen.withOpacity(0.5), size: 48)),
                  ),
                  const SizedBox(height: 8),
                  Text(song.title, style: AppTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(song.artist ?? 'Unknown Artist', style: AppTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFavouritesGrid() {
    if (_favourites.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingMD),
        child: Text('Add songs to favourites to see them here.', style: TextStyle(color: AppTheme.inactive)),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _favourites.length,
      itemBuilder: (context, index) {
        final song = _favourites[index];
        return ListTile(
          onTap: () => ref.read(playerProvider.notifier).playSong(song),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            ),
            child: const Icon(Icons.music_note, color: AppTheme.neonGreen),
          ),
          title: Text(song.title, style: AppTheme.titleMedium),
          subtitle: Text(song.artist ?? 'Unknown Artist', style: AppTheme.bodySmall),
          trailing: const Icon(Icons.favorite, color: AppTheme.neonGreen, size: 20),
        );
      },
    );
  }
}
