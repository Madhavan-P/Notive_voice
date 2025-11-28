// import 'dart:async';
// import 'dart:convert';
// import 'dart:ui';
// import 'package:crypto/crypto.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
// import 'package:get/get_rx/src/rx_types/rx_types.dart';
// import 'package:notification_listener_service/notification_event.dart';
// import 'package:notification_listener_service/notification_listener_service.dart';
// import 'package:notivevoice/Services/speak_service.dart';

// @pragma('vm:entry-point')
// class BackgroundService {
//   RxList<ServiceNotificationEvent> notificationList =
//       RxList<ServiceNotificationEvent>();

//   static final List<String> _speechQueue = [];
//   static bool _isSpeaking = false;

//   // To prevent duplicates
//   static final Set<String> _recentMessages = {};

//   static Future<void> initialize() async {
//     final service = FlutterBackgroundService();

//     await service.configure(
//       androidConfiguration: AndroidConfiguration(
//         onStart: onServiceStarted, // must return FutureOr<bool>
//         isForegroundMode: true,
//         autoStart: true,
//         autoStartOnBoot: true,
//         // notificationChannelId: 'nativevoice_channel',
//         // foregroundServiceNotificationId: 888,
//         // foregroundServiceType: AndroidForegroundType.dataSync,
//       ),
//       iosConfiguration: IosConfiguration(
//         onForeground: onServiceStarted,
//         onBackground: onIosBackground,
//       ),
//     );

//     service.startService();
//   }

//   static String? extractAmount(String text) {
//     final regex = RegExp(
//       r'(₹|rs\.?\s?)(\s*\d[\d,]*\.?\d{0,2})',
//       caseSensitive: false,
//     );

//     final match = regex.firstMatch(text);
//     if (match == null) return null;

//     // Remove all except digits and decimal
//     return match.group(2)!.replaceAll(RegExp(r'[^0-9.]'), '');
//   }

//   static bool isValidPaymentNotification(String title, String text) {
//     final lowerTitle = title.toLowerCase();
//     final lowerText = text.toLowerCase();

//     // True payment keywords
//     const paymentKeywords = [
//       "paid you",
//       "sent you",
//       "credited",
//       "received",
//       "money received",
//       "has paid you",
//     ];

//     // Promotional keywords – reject
//     const invalidKeywords = [
//       "cashback",
//       "offer",
//       "reward",
//       "scratch",
//       "won",
//       "earn",
//       "off",
//       "sale",
//       "voucher",
//       "discount",
//     ];

//     // Block if any invalid keyword is found
//     for (var bad in invalidKeywords) {
//       if (lowerTitle.contains(bad) || lowerText.contains(bad)) {
//         return false;
//       }
//     }

//     // Allow ONLY if true payment keywords exist
//     for (var key in paymentKeywords) {
//       if (lowerTitle.contains(key) || lowerText.contains(key)) {
//         return true;
//       }
//     }

//     return false;
//   }

//   static void _addToSpeechQueue(String text) {
//     print("queue Function");
//     if (text.trim().isEmpty) return;
//     _speechQueue.add(text);
//     _processSpeechQueue();
//   }

//   static void _processSpeechQueue() async {
//     if (_isSpeaking || _speechQueue.isEmpty) return;

//     _isSpeaking = true;
//     String nextText = _speechQueue.removeAt(0);

//     print("speak Function");

//     Speak(nextText);

//     _isSpeaking = false;
//     _processSpeechQueue();
//   }

//   @pragma('vm:entry-point')
//   static Future<bool> onServiceStarted(ServiceInstance service) async {
//     // register plugins for background isolate
//     try {
//       DartPluginRegistrant.ensureInitialized();
//     } catch (e) {
//       print("DPR error: $e");
//     }

//     if (service is AndroidServiceInstance) {
//       service.setForegroundNotificationInfo(
//         title: "NativeVoice Running",
//         content: "Listening for notifications...",
//       );
//       try {
//         await service.setAsForegroundService();
//         print("Service promoted to foreground");
//       } catch (e) {
//         print("setAsForegroundService failed: $e");
//       }
//     }

//     final List<String> _paymentApps = [
//       'com.google.android.apps.nbu.paisa.user',
//       'net.one97.paytm',
//       'com.phonepe.app',
//     ];

//     try {
//       NotificationListenerService.notificationsStream.listen((event) async {
//         if (event == null) return;
//         if (!_paymentApps.contains(event.packageName)) return;

//         final title = event.title?.trim() ?? "";
//         final content = event.content?.trim() ?? "";

//         if (content.isEmpty) return;

//         // FILTER VALID PAYMENT NOTIFICATIONS
//         if (!isValidPaymentNotification(title, content)) {
//           print("❌ Not a payment received notification – ignored");
//           return;
//         }

//         // Cast id to String
//         final uniqueId =
//             event.id?.toString() ?? "${event.packageName}_${title}_$content";

//         // Prevent duplicate reads
//         if (_recentMessages.contains(uniqueId)) {
//           print("Duplicate skipped: $uniqueId");
//           return;
//         }
//         _recentMessages.add(uniqueId);

//         // Automatically release ID after 5 seconds
//         Future.delayed(const Duration(seconds: 5), () {
//           _recentMessages.remove(uniqueId);
//         });

//         String? Amount = extractAmount(content);

//         if (Amount == null || Amount.isEmpty) {
//           print("No amount found in notification");
//           return;
//         }

//         print(Amount);

//         String English = number_to_wordEnglish(Amount);
//         String Tamil = number_to_wordTamil(Amount);

//         print(English);
//         print(Tamil);

//         try {
//           // Speak(English, Tamil);
//           // print("Spoken in background isolate");
//           // Push to queue
//           // messageQueue.add({"eng": English, "tam": Tamil});

//           // Start processing
//           _addToSpeechQueue(English);
//         } catch (e) {
//           print("Background Speak() failed: $e  -> forwarding to main isolate");

//           // Send to main isolate to handle TTS (safer on some devices)
//           FlutterBackgroundService().invoke("forward_to_main", {
//             "eng": English,
//             "tam": Tamil,
//           });
//         }
//       });
//       print("Notification stream listener attached in background isolate");
//     } catch (e) {
//       print("Error attaching notification stream: $e");
//     }

//     print("Background service started");

//     // Example: handle commands from main isolate
//     service.on('stopService').listen((event) {
//       service.stopSelf();
//     });

//     // Example: repeat a task every 10 sec
//     Timer.periodic(const Duration(seconds: 10), (timer) async {
//       print("Background task running...");
//       // Speak("Hello", "வணக்கம்");
//       // number_to_word("1,000");
//     });

//     print("Background service fully started");
//     return true; // ✅ must return bool
//   }

//   @pragma('vm:entry-point')
//   static bool onIosBackground(ServiceInstance service) {
//     return true;
//   }
// }

// // final List<String> _paymentApps = [
// //   'com.google.android.apps.nbu.paisa.user',
// //   'net.one97.paytm',
// //   'com.phonepe.app',
// // ];

// // void listenToNotifications() {
// //   NotificationListenerService.notificationsStream.listen((event) {
// //     if (event == null) return;
// //     if (!_paymentApps.contains(event.packageName)) return;

// //     final text = event.title?.trim() ?? "";
// //     if (text.isEmpty) return;

// //     // // Prevent duplicate notifications
// //     // String uniqueId = "${event.packageName}_${event.timeStamp}";
// //     // if (seen.contains(uniqueId)) return;
// //     // seen.add(uniqueId);

// //     // notificationList.add(event);

// //     // Send to background service
// //     FlutterBackgroundService().invoke("speak_payment", {
// //       "title": event.content,
// //       "text": event.content,
// //     });
// //   });
// // }

import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:crypto/crypto.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:notivevoice/Services/speak_service.dart';

@pragma('vm:entry-point')
class BackgroundService {
  // FIFO queue
  static final List<String> _speechQueue = [];
  static bool _isSpeaking = false;

  // Unique recently processed notifications
  static final Set<String> processedHashes = {};

  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onServiceStarted,
        isForegroundMode: true,
        autoStart: true,
        autoStartOnBoot: true,
      ),
      iosConfiguration: IosConfiguration(
        onForeground: onServiceStarted,
        onBackground: onIosBackground,
      ),
    );

    service.startService();
  }

  // Create unique digest
  static String computeHash(String package, String title, String content) {
    final input = "$package|$title|$content";
    return sha256.convert(utf8.encode(input)).toString();
  }

  static String? extractAmount(String text) {
    final regex = RegExp(
      r'(₹|rs\.?\s?)(\s*\d[\d,]*\.?\d{0,2})',
      caseSensitive: false,
    );

    final match = regex.firstMatch(text);
    if (match == null) return null;

    return match.group(2)!.replaceAll(RegExp(r'[^0-9.]'), '');
  }

  static bool isValidPaymentNotification(String title, String text) {
    final lowerTitle = title.toLowerCase();
    final lowerText = text.toLowerCase();

    const paymentKeywords = [
      "paid you",
      "sent you",
      "credited",
      "received",
      "money received",
      "has paid you",
    ];

    const invalidKeywords = [
      "cashback",
      "offer",
      "reward",
      "scratch",
      "won",
      "earn",
      "off",
      "sale",
      "voucher",
      "discount",
    ];

    for (var bad in invalidKeywords) {
      if (lowerTitle.contains(bad) || lowerText.contains(bad)) return false;
    }

    for (var key in paymentKeywords) {
      if (lowerTitle.contains(key) || lowerText.contains(key)) return true;
    }

    return false;
  }

  static void addToQueue(String text) {
    if (text.trim().isEmpty) return;

    _speechQueue.add(text);
    processQueue();
  }

  static void processQueue() async {
    if (_isSpeaking || _speechQueue.isEmpty) return;

    _isSpeaking = true;
    String nextText = _speechQueue.removeAt(0);

    Speak(nextText);

    // Small delay between speeches
    await Future.delayed(const Duration(milliseconds: 500));

    _isSpeaking = false;

    processQueue();
  }

  @pragma('vm:entry-point')
  static Future<bool> onServiceStarted(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: "NativeVoice Running",
        content: "Listening for notifications...",
      );
      await service.setAsForegroundService();
    }

    final allowedApps = [
      "com.google.android.apps.nbu.paisa.user",
      "net.one97.paytm",
      "com.phonepe.app",
    ];

    NotificationListenerService.notificationsStream.listen((event) async {
      if (event == null) return;
      if (!allowedApps.contains(event.packageName)) return;

      final title = event.title?.trim() ?? "";
      final content = event.content?.trim() ?? "";
      if (content.isEmpty) return;

      if (!isValidPaymentNotification(title, content)) return;

      // UNIQUE HASH
      final hash = computeHash(event.packageName!, title, content);

      // Reject duplicates
      if (processedHashes.contains(hash)) {
        print("Duplicate Prevented ❌: $hash");
        return;
      }

      processedHashes.add(hash);

      // Remove after 5 seconds → allows new payment later
      Future.delayed(const Duration(seconds: 5), () {
        processedHashes.remove(hash);
      });

      final amount = extractAmount(content);
      if (amount == null) return;

      final english = number_to_wordEnglish(amount);

      addToQueue(english);
    });

    return true;
  }

  @pragma('vm:entry-point')
  static bool onIosBackground(ServiceInstance service) {
    return true;
  }
}
