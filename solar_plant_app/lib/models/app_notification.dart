import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum NotifType { fault, warning, info, resolved }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotifType type;
  final String plant;
  final Color plantColor;
  final DateTime time;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.plant,
    required this.plantColor,
    required this.time,
    required this.isRead,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        plant: plant,
        plantColor: plantColor,
        time: time,
        isRead: isRead ?? this.isRead,
      );

  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppNotification(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: NotifType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => NotifType.info,
      ),
      plant: data['plant'] ?? '',
      plantColor: Color(
        int.tryParse(data['plantColorHex'].toString()) ?? 0xFF4CAF50,
      ),
      time: (data['createdAt'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
    );
  }

  // Type color
  Color get typeColor {
    switch (type) {
      case NotifType.fault:    return const Color(0xFFE53935);
      case NotifType.warning:  return const Color(0xFFFB8C00);
      case NotifType.info:     return const Color(0xFF1E88E5);
      case NotifType.resolved: return const Color(0xFF43A047);
    }
  }

  // Type icon
  IconData get typeIcon {
    switch (type) {
      case NotifType.fault:    return Icons.error_outline;
      case NotifType.warning:  return Icons.warning_amber_outlined;
      case NotifType.info:     return Icons.info_outline;
      case NotifType.resolved: return Icons.check_circle_outline;
    }
  }

  // Type label
  String get typeLabel {
    switch (type) {
      case NotifType.fault:    return 'Fault';
      case NotifType.warning:  return 'Warning';
      case NotifType.info:     return 'Info';
      case NotifType.resolved: return 'Resolved';
    }
  }

  // Time ago
  String get timeAgo {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}