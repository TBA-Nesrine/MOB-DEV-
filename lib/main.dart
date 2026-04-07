import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await initializeService();
  }

  runApp(const MyApp());
}

// ------------------------ SERVICE ------------------------

void onStart(ServiceInstance service) async {
  final player = AudioPlayer();

  // 🔊 Lecture audio en background
  await player.setAsset('assets/sounds/music.mp3');
  player.play();

  // ⏹ Stop service + audio
  service.on('stopService').listen((event) {
    player.stop();
    service.stopSelf();
  });
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    iosConfiguration: IosConfiguration(),
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,

      // 🔔 notification
      notificationChannelId: 'audio_service',
      initialNotificationTitle: 'Audio Service',
      initialNotificationContent: 'Lecture audio en cours...',
    ),
  );
}

// ------------------------ APP ------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TP3 Audio + Service',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'TP3 Audio + Service'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AudioPlayer player = AudioPlayer();

  // 🔊 Audio local (Exo 1)
  Future<void> playAudio() async {
    await player.setAsset('assets/sounds/music.mp3');
    player.play();
  }

  void stopAudio() {
    player.stop();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🎵 Exercice 1
            ElevatedButton(
              onPressed: playAudio,
              child: const Text("Play Audio (UI)"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: stopAudio,
              child: const Text("Stop Audio (UI)"),
            ),

            const SizedBox(height: 20),

            // 🚀 Exercice 3
            if (!kIsWeb) ...[
              ElevatedButton(
                onPressed: () {
                  FlutterBackgroundService().startService();
                },
                child: const Text("Start Audio Service"),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () {
                  FlutterBackgroundService().invoke("stopService");
                },
                child: const Text("Stop Service"),
              ),
            ] else
              const Text("Service non supporté sur Web"),
          ],
        ),
      ),
    );
  }
}
