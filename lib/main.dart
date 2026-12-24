import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'features/playback/data/audio_player_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final audioHandler = await AudioService.init(
    builder: MeloraAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'melora.playback',
      androidNotificationChannelName: 'Melora playback',
      androidNotificationChannelDescription:
          'Playback controls for local music',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      preloadArtwork: true,
    ),
  );
  configureDependencies(audioHandler: audioHandler);
  runApp(const MeloraApp());
}
