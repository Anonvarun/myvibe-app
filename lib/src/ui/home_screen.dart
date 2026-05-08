import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../services/hive_repository.dart';
import '../models/song.dart';
import '../models/mood.dart';
import 'widgets/mini_player_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Provider.of<HiveRepository>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MYVIBE'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.accent),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Recent Songs'),
            FutureBuilder<List<Song>>(
              future: repository.getRecentSongs(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState('No recent songs');
                }
                return _buildHorizontalList(snapshot.data!);
              },
            ),
            _buildSectionHeader('Favourites'),
            FutureBuilder<List<Song>>(
              future: repository.getFavouriteSongs(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState('No favourites yet');
                }
                return _buildHorizontalList(snapshot.data!);
              },
            ),
            _buildSectionHeader('Moods'),
            FutureBuilder<List<Mood>>(
              future: repository.getAllMoods(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildMoodChips(['Chill', 'Gym', 'Late Night', 'Workout']); // Defaults
                }
                return _buildMoodChips(snapshot.data!.map((m) => m.name).toList());
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayerBar(),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        message,
        style: TextStyle(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
      ),
    );
  }

  Widget _buildHorizontalList(List<Song> songs) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/player', arguments: song),
            child: Container(
              width: 140,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.muted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.muted,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        image: DecorationImage(
                          image: NetworkImage(song.albumArtUrl ?? 'https://via.placeholder.com/150'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMoodChips(List<String> moods) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: moods.map((mood) => ActionChip(
          label: Text(mood),
          backgroundColor: AppColors.muted.withOpacity(0.3),
          onPressed: () {},
        )).toList(),
      ),
    );
  }
}

