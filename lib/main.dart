import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:notification_listener_service/notification_event.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:notivevoice/Services/SmsController.dart';
import 'package:notivevoice/Services/disable_battery_optimized.dart';
import 'package:notivevoice/tts_help.dart';
import 'services/background_service.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
// import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Permission.notification.isDenied.then((value) {
    if (value) {
      Permission.notification.request();
    }
  });

  // Initialize background service
  await BackgroundService.initialize();

  // Initialize both languages
  // await NativeTTS.init('en-IN'); // English
  // await NativeTTS.init('ta-IN'); // Tamil

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // FlutterTts flutterTts = FlutterTts();
  // List<dynamic> voices = [];
  // int currentVoiceIndex = 0;

  // @override
  // void initState() {
  //   super.initState();
  //   // _loadVoices();
  // }

  // Future<void> _loadVoices() async {
  //   voices = await flutterTts.getVoices; // fetch all available voices
  //   voices = voices
  //       .where((v) => v['locale'].toString().startsWith('en'))
  //       .toList(); // only English
  //   print("Available English voices: $voices");

  //   if (voices.isNotEmpty) {
  //     _speakNextVoice();
  //   }
  // }

  // Future<void> _speakNextVoice() async {
  //   if (voices.isEmpty) return;

  //   var voice = voices[currentVoiceIndex];
  //   print("Speaking with voice: ${voice['name']} (${voice['locale']})");

  //   await flutterTts.setVoice(voice); // set the voice
  //   await flutterTts.setLanguage(voice['locale']); // set language
  //   await flutterTts.setSpeechRate(0.4);
  //   await flutterTts.setVolume(1.0);
  //   await flutterTts.setPitch(1.0);
  //   await flutterTts.awaitSpeakCompletion(true);

  //   await flutterTts.speak("Hello! This is a sample voice test.");

  //   // Wait a bit before next voice
  //   Future.delayed(const Duration(seconds: 2), _speakNextVoice);

  //   // Move to next voice after speaking
  //   currentVoiceIndex = (currentVoiceIndex + 1) % voices.length;
  // }

  late final NotificationController smsController;
  @override
  void initState() {
    super.initState();

    smsController = Get.put(NotificationController());
  }

  StreamSubscription<ServiceNotificationEvent>? _subscription;

  /// Store only first-time notifications
  Set<String> processedMessages = {};

  /// Store events for debugging
  List<ServiceNotificationEvent> eventQueue = [];

  /// Store processed message logs
  List<Map<String, dynamic>> messages = [];
  int autoId = 0;

  void printLogs() {
    print("===============================================");
    print("MESSAGES:");
    print(messages);
    print("PROCESSED KEYS:");
    print(processedMessages);
    print("RAW QUEUE:");
    print(eventQueue);
    print("===============================================");
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text("Native voice")),
        body: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                openBatteryOptimizationSettings();
              },
              child: Text("Open Battery Settings"),
            ),
            SizedBox(height: 50),
            Obx(() {
              final running = smsController.isServiceRunning.value;

              return ElevatedButton.icon(
                onPressed: () async {
                  smsController.requestForPermission();

                  // if (running) {
                  //   Btntext = "Disable Permission";
                  // } else {
                  //   Btntext = "Enable Permission";
                  // }
                },
                icon: const Icon(Icons.notifications_active),
                label: Text(
                  running ? "Disable Permission" : "Enable Permission",
                ),

                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }),
            TextButton(
              onPressed: () {
                _subscription = NotificationListenerService.notificationsStream
                    .listen((event) {
                      /// Create UNIQUE KEY for duplicate detection
                      String key =
                          "${event.packageName}-${event.title}-${event.content}-${event.id}-${event.hasRemoved}";

                      /// If we've already processed this message → ignore it
                      if (processedMessages.contains(key)) {
                        print("Duplicate ignored: $key");
                        return;
                      }

                      /// Add to processed list
                      processedMessages.add(key);

                      /// Store raw event (optional)
                      eventQueue.add(event);

                      /// Store formatted message
                      setState(() {
                        messages.add({
                          "custom id": ++autoId,
                          "title": event.title,
                          "content": event.content,
                          "package": event.packageName,
                          "removed": event.hasRemoved,
                        });
                      });

                      printLogs();
                    });
              },
              child: const Text("Start Stream"),
            ),
            // Center(
            //   child: Text(
            //     voices.isEmpty
            //         ? "Loading voices..."
            //         : "Testing voice: ${voices[currentVoiceIndex]['name']}",
            //     textAlign: TextAlign.center,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
