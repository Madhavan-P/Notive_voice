import 'package:get/get.dart';
import 'package:notification_listener_service/notification_event.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class NotificationController extends GetxController {
  // RxList<ServiceNotificationEvent> notificationList = RxList();
  // final Set<String> seen = {}; // avoid duplicates

  RxBool isServiceRunning = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkPermissionStatus();
      }

  void checkPermissionStatus() async {
    bool status = await NotificationListenerService.isPermissionGranted();
    isServiceRunning.value = status;
  }

  void requestForPermission() async {
    await NotificationListenerService.requestPermission();
    Future.delayed(const Duration(seconds: 1), () => checkPermissionStatus());
  }
}
