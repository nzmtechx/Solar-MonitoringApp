import 'package:cloud_firestore/cloud_firestore.dart';

class UserSettingsModel {
  final String name;
  final String email;
  final String role;
  final bool plantAlertsEnabled;
  final bool dailyReminderEnabled;

  const UserSettingsModel({
    required this.name,
    required this.email,
    required this.role,
    required this.plantAlertsEnabled,
    required this.dailyReminderEnabled,
  });

  factory UserSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserSettingsModel(
      name: data['name'] ?? 'User',
      email: data['email'] ?? '',
      role: data['role'] ?? 'Viewer',
      plantAlertsEnabled: data['plantAlertsEnabled'] ?? true,
      dailyReminderEnabled: data['dailyReminderEnabled'] ?? true,
    );
  }

  // Default
  factory UserSettingsModel.defaults(String email) {
    return UserSettingsModel(
      name: 'User',
      email: email,
      role: 'Viewer',
      plantAlertsEnabled: true,
      dailyReminderEnabled: true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
        'plantAlertsEnabled': plantAlertsEnabled,
        'dailyReminderEnabled': dailyReminderEnabled,
      };

  UserSettingsModel copyWith({
    String? name,
    String? email,
    String? role,
    bool? plantAlertsEnabled,
    bool? dailyReminderEnabled,
  }) {
    return UserSettingsModel(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      plantAlertsEnabled:
          plantAlertsEnabled ?? this.plantAlertsEnabled,
      dailyReminderEnabled:
          dailyReminderEnabled ?? this.dailyReminderEnabled,
    );
  }
}