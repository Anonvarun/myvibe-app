import 'dart:async';
import 'dart:io';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cloud_service.dart';
import '../services/db_service.dart';
import '../providers/player_provider.dart';

class SharingService {
  late StreamSubscription _intentDataStreamSubscription;
  final Ref _ref;

  SharingService(this._ref);

  void init() {
    // For sharing files while app is in memory
    _intentDataStreamSubscription = ReceiveSharingIntent.getMediaStream().listen((List<SharedMediaFile> value) {
      _handleSharedFiles(value);
    }, onError: (err) {
      print("getIntentDataStream error: $err");
    });

    // For sharing files while app is closed
    ReceiveSharingIntent.getInitialMedia().then((List<SharedMediaFile> value) {
      _handleSharedFiles(value);
    });
  }

  void dispose() {
    _intentDataStreamSubscription.cancel();
  }

  void _handleSharedFiles(List<SharedMediaFile> files) async {
    final cloud = _ref.read(cloudServiceProvider);
    
    for (var file in files) {
      if (file.path.toLowerCase().endsWith('.mp3')) {
        try {
          // TODO: Show a global neon green upload progress overlay
          final song = await cloud.uploadSong(File(file.path), onProgress: (sent, total) {
            print("Uploading: ${(sent / total * 100).toStringAsFixed(1)}%");
          });
          
          await DbService.putSong(song);
          print("Song uploaded and saved: ${song.title}");
        } catch (e) {
          print("Failed to upload shared file: $e");
        }
      }
    }
  }
}

final sharingServiceProvider = Provider<SharingService>((ref) => SharingService(ref));
