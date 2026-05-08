import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/db_service.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  List<Song> _downloadedSongs = [];
  bool _isLoading = true;
  String _totalSize = '0 MB';

  @override
  void initState() {
    super.initState();
    _loadDownloads();
  }

  Future<void> _loadDownloads() async {
    final songs = await DbService.getDownloadedSongs();
    final bytes = await DbService.getDownloadedStorageBytes();
    
    if (mounted) {
      setState(() {
        _downloadedSongs = songs;
        _totalSize = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Mode'),
        actions: [
          if (_downloadedSongs.isNotEmpty)
            TextButton(
              onPressed: _confirmClearAll,
              child: const Text('Clear All', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: Column(
        children: [
          // Storage Info Header
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.storage, color: AppTheme.neonGreen),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Storage Used', style: AppTheme.bodySmall),
                    Text(_totalSize, style: AppTheme.titleLarge.copyWith(color: AppTheme.neonGreen)),
                  ],
                ),
                const Spacer(),
                Text('${_downloadedSongs.length} songs', style: AppTheme.bodyMedium),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _downloadedSongs.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _downloadedSongs.length,
                        itemBuilder: (context, index) {
                          final song = _downloadedSongs[index];
                          return ListTile(
                            onTap: () => ref.read(playerProvider.notifier).playSong(song),
                            leading: const Icon(Icons.check_circle, color: AppTheme.neonGreen),
                            title: Text(song.title, style: AppTheme.titleMedium),
                            subtitle: Text('${song.artist ?? 'Unknown'} • ${song.fileSizeFormatted}', style: AppTheme.bodySmall),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppTheme.inactive),
                              onPressed: () => _removeDownload(song),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 64, color: AppTheme.inactive.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            'No songs downloaded for offline.',
            style: TextStyle(color: AppTheme.inactive),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select songs from library to download.',
            style: TextStyle(color: AppTheme.inactive, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _removeDownload(Song song) async {
    // TODO: Actually delete the file from disk
    await DbService.removeDownload(song.id);
    _loadDownloads();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed ${song.title} from device')),
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Offline Songs?'),
        content: const Text('This will remove all downloaded songs from your device. They will remain safe in the cloud.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              for (var song in _downloadedSongs) {
                await DbService.removeDownload(song.id);
              }
              Navigator.pop(context);
              _loadDownloads();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
