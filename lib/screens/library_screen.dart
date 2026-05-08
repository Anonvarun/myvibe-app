import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/db_service.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Song> _songs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    final songs = await DbService.searchSongs(_searchController.text);
    if (mounted) {
      setState(() {
        _songs = songs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadSongs(),
              decoration: InputDecoration(
                hintText: 'Search 1000+ songs...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.inactive),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadSongs();
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _songs.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: _songs.length,
                  itemBuilder: (context, index) {
                    final song = _songs[index];
                    return ListTile(
                      onTap: () => ref.read(playerProvider.notifier).playSong(song),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        ),
                        child: song.albumArtUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                child: Image.network(song.albumArtUrl!, fit: BoxFit.cover),
                              )
                            : const Icon(Icons.music_note, color: AppTheme.neonGreen),
                      ),
                      title: Text(
                        song.title,
                        style: AppTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        song.artist ?? 'Unknown Artist',
                        style: AppTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (song.isDownloaded)
                            const Icon(Icons.download_done, color: AppTheme.neonGreen, size: 16),
                          IconButton(
                            icon: const Icon(Icons.more_vert, size: 20),
                            onPressed: () => _showSongOptions(song),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // Trigger upload flow?
        backgroundColor: AppTheme.neonGreen,
        child: const Icon(Icons.cloud_upload_outlined, color: AppTheme.background),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: AppTheme.inactive.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty ? 'No songs in your library.' : 'No songs found.',
            style: AppTheme.bodyLarge.copyWith(color: AppTheme.inactive),
          ),
        ],
      ),
    );
  }

  void _showSongOptions(Song song) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(song.isFavourite ? Icons.favorite : Icons.favorite_border, color: AppTheme.neonGreen),
                title: Text(song.isFavourite ? 'Remove from Favourites' : 'Add to Favourites'),
                onTap: () async {
                  await DbService.toggleFavourite(song.id);
                  Navigator.pop(context);
                  _loadSongs();
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add, color: AppTheme.neonGreen),
                title: const Text('Add to Mood'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Show mood selection
                },
              ),
              ListTile(
                leading: const Icon(Icons.download, color: AppTheme.neonGreen),
                title: const Text('Download for Offline'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Trigger download
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete from Library', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Show confirmation
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
