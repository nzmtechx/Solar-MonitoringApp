// ignore_for_file: deprecated_member_use, avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_plant_app/models/user_setting_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/settings_tile.dart';

//  Provider 
final userSettingsProvider =
    StreamProvider<UserSettingsModel>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    return Stream.value(
        UserSettingsModel.defaults(''));
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snap) {
    if (!snap.exists) {
      return UserSettingsModel.defaults(
          user.email ?? '');
    }
    return UserSettingsModel.fromFirestore(snap);
  });
});

//  Screen 
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeProvider);
    final settingsAsync = ref.watch(userSettingsProvider);

    return Scaffold(
  backgroundColor: isDark
      ? AppColors.darkBackground
      : AppColors.lightBackground,
  body: SafeArea(
    child: settingsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
            color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Text('Error: $e',
            style: AppTextStyles.bodyMedium(context)),
      ),
      data: (settings) {
        print('NAME: ${settings.name}');
        print('ROLE: ${settings.role}');
        print('EMAIL: ${settings.email}');

        return ListView(  // ← return add kiya
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 20),
          children: [
            Text('Settings',
                style: AppTextStyles.headingLarge(context)),
            const SizedBox(height: 24),

            _ProfileCard(
              settings: settings,
              isDark: isDark,
              onEdit: () =>
                  _showEditProfileDialog(context, settings),
            ),
            const SizedBox(height: 24),

            _SectionTitle(title: 'Appearance', isDark: isDark),
            const SizedBox(height: 10),
            SettingsTile(
              icon: Icons.dark_mode_outlined,
              iconColor: AppColors.primary,
              title: 'Dark Mode',
              subtitle: 'Switch between light and dark',
              isDark: isDark,
              trailing: Switch(
                value: themeMode == ThemeMode.dark,
                activeColor: AppColors.primary,
                onChanged: (_) => ref
                    .read(themeProvider.notifier)
                    .toggleTheme(),
              ),
            ),
            const SizedBox(height: 24),

            _SectionTitle(title: 'Plants', isDark: isDark),
            const SizedBox(height: 10),
            _PlantsTiles(isDark: isDark),
            const SizedBox(height: 24),

            _SectionTitle(title: 'Notifications', isDark: isDark),
            const SizedBox(height: 10),
            SettingsTile(
              icon: Icons.notifications_outlined,
              iconColor: AppColors.hnds,
              title: 'Plant Alerts',
              subtitle: 'Fault and warning notifications',
              isDark: isDark,
              trailing: Switch(
                value: settings.plantAlertsEnabled,
                activeColor: AppColors.primary,
                onChanged: (val) =>
                    _updateSetting('plantAlertsEnabled', val),
              ),
            ),
            SettingsTile(
              icon: Icons.summarize_outlined,
              iconColor: AppColors.meridian,
              title: 'Daily Report Reminder',
              subtitle: 'Remind to submit daily data',
              isDark: isDark,
              trailing: Switch(
                value: settings.dailyReminderEnabled,
                activeColor: AppColors.primary,
                onChanged: (val) =>
                    _updateSetting('dailyReminderEnabled', val),
              ),
            ),
            const SizedBox(height: 24),

            _SectionTitle(title: 'App', isDark: isDark),
            const SizedBox(height: 10),
            SettingsTile(
              icon: Icons.info_outline,
              iconColor: AppColors.lightTextSecondary,
              title: 'App Version',
              subtitle: 'Solar Plant App v1.0.0',
              isDark: isDark,
            ),
            SettingsTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: AppColors.lightTextSecondary,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              isDark: isDark,
              onTap: () => context.push('/privacy-policy'),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 24),

            _SignOutButton(context: context),
            const SizedBox(height: 20),
          ],
        );
      }, 
    ),
  ),
);
  }

  //  Firestore update 
  void _updateSetting(String field, dynamic value) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({field: value}, SetOptions(merge: true));
  }

  //  Edit Profile Dialog 
  void _showEditProfileDialog(
      BuildContext context, UserSettingsModel settings) {
    final nameCtrl =
        TextEditingController(text: settings.name);
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark
            ? AppColors.darkCardBg
            : AppColors.lightCardBg,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Profile',
            style: AppTextStyles.headingSmall(context)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: AppTextStyles.bodyMedium(context),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle:
                    AppTextStyles.caption(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                      color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: AppTextStyles.bodySmall(context)),
          ),
          GestureDetector(
            onTap: () {
              final user =
                  FirebaseAuth.instance.currentUser;
              if (user != null &&
                  nameCtrl.text.trim().isNotEmpty) {
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .set(
                        {'name': nameCtrl.text.trim()},
                        SetOptions(merge: true));
              }
              Navigator.pop(ctx);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Save',
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//  Profile Card 
class _ProfileCard extends StatelessWidget {
  final UserSettingsModel settings;
  final bool isDark;
  final VoidCallback onEdit;

  const _ProfileCard({
    required this.settings,
    required this.isDark,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                settings.name.isNotEmpty
                    ? settings.name[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(settings.name,
                    style:
                        AppTextStyles.headingSmall(context)),
                Text(
                  settings.role,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.primary),
                ),
                Text(settings.email,
                    style: AppTextStyles.caption(context)),
              ],
            ),
          ),

          // Edit button
          IconButton(
            onPressed: onEdit,
            icon: Icon(
              Icons.edit_outlined,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

//  Plants Tiles — from Firestore 
class _PlantsTiles extends StatelessWidget {
  final bool isDark;
  const _PlantsTiles({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('plants')
          .orderBy('name')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 40,
            child: Center(
              child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2),
            ),
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final name = data['name'] ?? doc.id;
            final hasFault = data['hasFault'] ?? false;
            final color = Color(
              int.tryParse(
                      data['colorHex'].toString()) ??
                  0xFF4CAF50,
            );

            return SettingsTile(
              icon: Icons.solar_power_outlined,
              iconColor: color,
              title: name,
              subtitle: hasFault
                  ? 'Fault detected'
                  : 'Operating normally',
              isDark: isDark,
              trailing: Icon(
                hasFault
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle,
                color: hasFault
                    ? AppColors.warning
                    : AppColors.success,
                size: 20,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

//  Section Title 
class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionTitle(
      {required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.labelText(context).copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

//  Sign Out Button 
class _SignOutButton extends StatelessWidget {
  final BuildContext context;
  const _SignOutButton({required this.context});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await FirebaseAuth.instance.signOut();
        if (context.mounted) context.go('/login');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.error.withOpacity(0.2),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout,
                color: AppColors.error, size: 20),
            const SizedBox(width: 10),
            Text(
              'Sign Out',
              style: AppTextStyles.bodyLarge(context).copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}