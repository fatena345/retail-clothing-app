
import 'package:geeta/core/constants/app_string.dart';
import 'package:geeta/core/services/firebase/notifications_service.dart';
import 'package:geeta/model/notification/notification_model.dart';
import 'package:get/get.dart';

class NotificationsController extends GetxController {
  final NotificationsService _service = Get.find();

  final RxList<NotificationModel> notifications =
      <NotificationModel>[].obs;

  final RxBool isLoading = false.obs;

  int get unreadCount =>
      notifications.where((item) => !item.isRead).length;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;

    try {
      final result = await _service.getNotifications();
      notifications.assignAll(result);
    } catch (e) {
      Get.snackbar(AppString.error, AppString.couldNotLoadNotifications);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(NotificationModel notification) async {
    if (notification.isRead || notification.id == null) return;

    await _service.markAsRead(notification.id!);

    final index = notifications.indexWhere(
      (item) => item.id == notification.id,
    );

    if (index != -1) {
      notifications[index] = NotificationModel(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        type: notification.type,
        payload: notification.payload,
        createdAt: notification.createdAt,
        isRead: true,
      );
    }
  }

  Future<void> deleteNotification(NotificationModel notification) async {
    if (notification.id == null) return;

    await _service.deleteNotification(notification.id!);

    notifications.removeWhere(
      (item) => item.id == notification.id,
    );
  }

  Future<void> clearAll() async {
    await _service.clearNotifications();
    notifications.clear();
  }
}
