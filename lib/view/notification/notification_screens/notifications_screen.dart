
import 'package:flutter/material.dart';
import 'package:geeta/view/notification/notification_controllers/notifications_controller.dart';
import 'package:geeta/view/notification/notification_screens/widgets/empty_state.dart';
import 'package:geeta/view/notification/notification_screens/widgets/notification_card.dart';
import 'package:get/get.dart';

class NotificationsScreen extends GetView<NotificationsController> {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: controller.clearAll,
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.notifications.isEmpty) {
          return emptyState();
        }

        return RefreshIndicator(
          onRefresh: controller.loadNotifications,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${controller.unreadCount} unread notifications',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              ...controller.notifications.map(
                (notification) => notificationCard(notification),
              ),
            ],
          ),
        );
      }),
    );
  }

 

 
}
