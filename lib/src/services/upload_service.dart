import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../models/song.dart';
import 'hive_repository.dart';

class UploadService {
  final HiveRepository repository;
  // Placeholder: Replace with your actual Cloudflare Worker URL
  final String workerUrl = 'https://myvibe-worker.your-subdomain.workers.dev/upload';

  UploadService(this.repository);

  void init() {
    // For sharing files while the app is in memory
    ReceiveSharingIntent.getMediaStream().listen((List<SharedMediaFile> value) {
      _handleSharedFiles(value);
    }, onError: (err) {
      print("getIntentDataStream error: $err");
    });

    // For sharing files while the app is closed
    ReceiveSharingIntent.getInitialMedia().then((List<SharedMediaFile> value) {
      _handleSharedFiles(value);
    });
  }

  void _handleSharedFiles(List<SharedMediaFile> files) {
    for (var file in files) {
      if (file.path.endsWith('.mp3')) {
        _uploadFile(File(file.path));
      }
    }
  }

  Future<void> _uploadFile(File file) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(workerUrl));
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      
      final response = await request.send();
      
      if (response.statusCode == 200) {
        // Parse metadata and save to Hive
        final song = Song()
          ..title = file.path.split('/').last.replaceAll('.mp3', '')
          ..artist = 'Unknown Artist'
          ..r2Key = 'songs/${file.path.split('/').last}'
          ..addedAt = DateTime.now()
          ..duration = 0 
          ..size = await file.length();
          
        await repository.saveSong(song);
        print('Upload successful and saved to local DB');
      }
    } catch (e) {
      print('Upload failed: $e');
    }
  }
}

