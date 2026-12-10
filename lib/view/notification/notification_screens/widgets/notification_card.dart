 import 'package:flutter/material.dart';
import 'package:geeta/core/constants/app_colors.dart';
import 'package:geeta/core/constants/app_fonts.dart';
import 'package:geeta/core/constants/app_values.dart';
import 'package:geeta/core/helpful_functions/format_date.dart';
import 'package:geeta/model/notification/notification_model.dart';
import 'package:geeta/view/notification/notification_controllers/notifications_controller.dart';
import 'package:get/get.dart';

Widget notificationCard(NotificationModel notification) {
    final color = _typeColor(notification.type);
    final icon = _typeIcon(notification.type);

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        Get.find<NotificationsController>().deleteNotification(notification);
      },
      background: Container(
        margin:  EdgeInsets.only(bottom: AppHeight.h12),
        padding: EdgeInsets.only(right: AppPaddingWidth.p20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(AppRadius.r18),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: AppColors.white,
        ),
      ),
      child: GestureDetector(
        onTap: () => Get.find<NotificationsController>().markAsRead(notification),
        child: Container(
          margin:  EdgeInsets.only(bottom:AppHeight.h12),
          padding:  EdgeInsets.symmetric(horizontal: AppPaddingWidth.p20, vertical: AppPaddingHeight.p15),
          decoration: BoxDecoration(
            color: notification.isRead
                ? AppColors.white
                :  AppColors.lightBackground,
            borderRadius: BorderRadius.circular(AppRadius.r18),
            border: Border.all(
              color: notification.isRead
                  ? AppColors.transparent
                  :AppColors.notificationBackground,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        fontSize: AppFontSize.s15,
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.bold,
                      ),
                    ),
                  SizedBox(height: AppHeight.h6),
                    Text(
                      notification.body,
                      style:  TextStyle(
                        color: AppColors.greyText,
                        fontSize: AppFontSize.s13,
                        height: 1.4,
                      ),
                    ),
                   SizedBox(height: AppHeight.h10),
                    Text(
                      formatDate(notification.createdAt),
                      style:  TextStyle(
                        color: AppColors.greyText,
                        fontSize: AppFontSize.s11,
                      ),
                    ),
                  ],
                ),
              ),

              if (!notification.isRead)
                Container(
                  width: AppWidth.w9,
                  height: AppHeight.h9,
                  margin: EdgeInsets.only(top: AppHeight.h5),
                  decoration: const BoxDecoration(
                    color: AppColors.notificationBackground,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'account':
        return Icons.person_outline_rounded;
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'security':
        return Icons.security_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }
  Color _typeColor(String type) {
    switch (type) {
      case 'account':
        return AppColors.blue;
      case 'order':
        return AppColors.green;
      case 'security':
        return AppColors.orange;
      default:
        return AppColors.greyText;
    }
  }