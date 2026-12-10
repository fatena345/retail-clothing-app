import 'package:flutter/foundation.dart';
import 'package:geeta/core/class/root_check_exception.dart';
import 'package:geeta/core/constants/app_string.dart';
import 'package:geeta/core/routes/app_routes.dart';
import 'package:geeta/core/services/firebase/notifications_service.dart';
import 'package:geeta/core/services/security/root_detection_service.dart';
import 'package:get/get.dart';

class PaymentController extends GetxController {
  final RootDetectionService _rootDetection = Get.find();
  final NotificationsService _notifications = Get.find();

  bool isProcessing = false;

  Future<void> pay() async {
    if (isProcessing) return;
    isProcessing = true;
    update();

    try {
      final blocked = await _isPaymentBlocked();

      if (blocked) {
        await _notifications.showLocal(
          title: AppString.rootDetectionNotificationTitle,
          body: AppString.rootDetectionNotificationMessage,
          data: {'type': 'security'},
        );
        Get.offNamed(AppRoutes.failedPlacing);
        return;
      }

      
      await _notifications.showLocal(
        title: AppString.paymentSuccessTitle,
        body: AppString.paymentSuccessBody,
        data: {'type': 'order'},
      );
      Get.offNamed(AppRoutes.success);
    } finally {
      isProcessing = false;
      if (!isClosed) update();
    }
  }

 
  Future<bool> _isPaymentBlocked() async {
    try {
      return await _rootDetection.isRooted();
    } on RootCheckException catch (e) {
      debugPrint('Root check failed, blocking payment: $e');
      return true;
    }
  }
}