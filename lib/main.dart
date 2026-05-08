import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/utils/constants.dart';
import 'src/ui/home_screen.dart';
import 'src/ui/player_screen.dart';
import 'src/services/hive_repository.dart';
import 'src/services/audio_service.dart';
import 'src/services/upload_service.dart';

late MyVibeAudioHandler audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  final hiveRepository = HiveRepository();
  await hiveRepository.init();
  
  // Initialize Audio Service
  audioHandler = await AudioService.init(
    builder: () => MyVibeAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.myvibe.channel.audio',
      androidNotificationChannelName: 'MYVIBE Playback',
      androidStopForegroundOnPause: true,
    ),
  );

  // Initialize Upload Service
  final uploadService = UploadService(hiveRepository);
  uploadService.init();
  
  runApp(
    MultiProvider(
      providers: [
        Provider<HiveRepository>.value(value: hiveRepository),
        Provider<MyVibeAudioHandler>.value(value: audioHandler),
        Provider<UploadService>.value(value: uploadService),
      ],
      child: const MyVibeApp(),
    ),
  );
}

class MyVibeApp extends StatelessWidget {
  const MyVibeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MYVIBE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/player': (context) => const PlayerScreen(),
      },
    );
  }
}

