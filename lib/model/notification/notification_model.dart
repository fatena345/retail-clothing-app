
import 'dart:convert';

class NotificationModel {
  final int? id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? payload;
  final DateTime createdAt;
  final bool isRead;

  NotificationModel({
    this.id,
    required this.title,
    required this.body,
    required this.type,
    this.payload,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'payload': payload == null ? null : jsonEncode(payload),
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead ? 1 : 0,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int,
      title: map['title'] as String,
      body: map['body'] as String,
      type: map['type'] as String,
      payload: map['payload'] == null
          ? null
          : Map<String, dynamic>.from(
              jsonDecode(map['payload'] as String),
            ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      isRead: map['isRead'] == 1,
    );
  }
}
