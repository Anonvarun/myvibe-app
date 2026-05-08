import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/db_service.dart';
import '../models/mood.dart';

class MoodsScreen extends ConsumerStatefulWidget {
  const MoodsScreen({super.key});

  @override
  ConsumerState<MoodsScreen> createState() => _MoodsScreenState();
}

class _MoodsScreenState extends ConsumerState<MoodsScreen> {
  List<Mood> _moods = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMoods();
  }

  Future<void> _loadMoods() async {
    final moods = await DbService.getAllMoods();
    if (mounted) {
      setState(() {
        _moods = moods;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Moods'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _moods.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: _moods.length,
                  itemBuilder: (context, index) {
                    final mood = _moods[index];
                    return GestureDetector(
                      onTap: () {
                        // TODO: Navigate to mood detail screen
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(mood.emoji, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 8),
                            Text(
                              mood.name,
                              style: AppTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${mood.songCount} songs',
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateMoodDialog,
        backgroundColor: AppTheme.neonGreen,
        child: const Icon(Icons.add, color: AppTheme.background),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mood_outlined, size: 64, color: AppTheme.inactive.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            'Create your first mood vibe!',
            style: TextStyle(color: AppTheme.inactive),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _showCreateMoodDialog,
            child: const Text('Add Mood'),
          ),
        ],
      ),
    );
  }

  void _showCreateMoodDialog() {
    final nameController = TextEditingController();
    String selectedEmoji = '🎵';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Mood'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'e.g., Late Night Drive',
                ),
              ),
              const SizedBox(height: 16),
              const Text('Pick an emoji (optional)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['🔥', '🌙', '💪', '😭', '🚗', '🏖️'].map((emoji) {
                  return GestureDetector(
                    onTap: () {
                      selectedEmoji = emoji;
                      (context as Element).markNeedsBuild();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selectedEmoji == emoji ? AppTheme.neonGreen.withOpacity(0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final mood = Mood()
                    ..name = nameController.text
                    ..emoji = selectedEmoji;
                  await DbService.putMood(mood);
                  Navigator.pop(context);
                  _loadMoods();
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
}
