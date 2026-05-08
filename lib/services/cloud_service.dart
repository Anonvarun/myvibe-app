import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../models/song.dart';

class CloudService {
  // TODO: Replace with actual Worker URL from environment or settings
  static const String workerUrl = 'https://myvibe-worker.your-subdomain.workers.dev';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: workerUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));

  /// Get a signed streaming URL for a song
  Future<String> getStreamingUrl(String cloudKey) async {
    try {
      final response = await _dio.get('/stream', queryParameters: {'key': cloudKey});
      if (response.statusCode == 200) {
        return response.data['url'];
      }
      throw Exception('Failed to get streaming URL');
    } catch (e) {
      throw Exception('Cloud error: $e');
    }
  }

  /// Upload an MP3 file to R2 via the Worker
  Future<Song> uploadSong(File file, {Function(int, int)? onProgress}) async {
    try {
      String fileName = file.path.split('/').last;
      
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          contentType: MediaType('audio', 'mpeg'),
        ),
      });

      final response = await _dio.post(
        '/upload',
        data: formData,
        onSendProgress: onProgress,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        return Song()
          ..cloudKey = data['key']
          ..title = data['title'] ?? fileName.replaceAll('.mp3', '')
          ..artist = data['artist'] ?? 'Unknown Artist'
          ..album = data['album']
          ..durationMs = data['durationMs'] ?? 0
          ..fileSize = file.lengthSync()
          ..mimeType = 'audio/mpeg'
          ..createdAt = DateTime.now();
      }
      throw Exception('Failed to upload song');
    } catch (e) {
      throw Exception('Upload error: $e');
    }
  }

  /// Delete a song from R2
  Future<void> deleteFromCloud(String cloudKey) async {
    try {
      await _dio.delete('/delete', queryParameters: {'key': cloudKey});
    } catch (e) {
      throw Exception('Delete error: $e');
    }
  }
}
