  import 'package:flutter/material.dart';
import 'package:geeta/core/constants/app_string.dart';

Widget emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F3),
              borderRadius: BorderRadius.circular(35),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 55,
              color: Color(0xFF239B8E),
            ),
          ),
          const SizedBox(height: 20),
           Text(
            AppString.noNotifications,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppString.noNotificationsSubTitle,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
