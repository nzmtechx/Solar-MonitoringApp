import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          children: [
            Text('Settings', style: AppTextStyles.headingLarge(context)),

            const SizedBox(height: 24),

            // Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Syeda Natalia',
                          style: AppTextStyles.headingSmall(context),
                        ),
                        Text(
                          'Admin',
                          style: AppTextStyles.bodySmall(context).copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          'syedanatalia786@gmail.com',
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.edit_outlined,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Appearance Section
            _SectionTitle(title: 'Appearance', isDark: isDark),
            const SizedBox(height: 10),

            // Theme Toggle
            _SettingsTile(
              icon: Icons.dark_mode_outlined,
              iconColor: AppColors.primary,
              title: 'Dark Mode',
              subtitle: 'Switch between light and dark',
              isDark: isDark,
              trailing: Switch(
                value: themeMode == ThemeMode.dark,
                activeColor: AppColors.primary,
                onChanged: (value) {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
              ),
            ),

            const SizedBox(height: 24),

            // Plants Section
            _SectionTitle(title: 'Plants', isDark: isDark),
            const SizedBox(height: 10),

            _SettingsTile(
              icon: Icons.solar_power_outlined,
              iconColor: AppColors.helios,
              title: 'Helios',
              subtitle: 'Helios Power Ltd.',
              isDark: isDark,
              trailing: Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 20,
              ),
            ),
            _SettingsTile(
              icon: Icons.solar_power_outlined,
              iconColor: AppColors.meridian,
              title: 'Meridian',
              subtitle: 'Meridian Energy',
              isDark: isDark,
              trailing: Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 20,
              ),
            ),
            _SettingsTile(
              icon: Icons.solar_power_outlined,
              iconColor: AppColors.hnds,
              title: 'HNDS',
              subtitle: 'HNDS Energy',
              isDark: isDark,
              trailing: Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 20,
              ),
            ),

            const SizedBox(height: 24),

            // Notifications Section
            _SectionTitle(title: 'Notifications', isDark: isDark),
            const SizedBox(height: 10),

            _SettingsTile(
              icon: Icons.notifications_outlined,
              iconColor: AppColors.hnds,
              title: 'Plant Alerts',
              subtitle: 'Fault and warning notifications',
              isDark: isDark,
              trailing: Switch(
                value: true,
                activeColor: AppColors.primary,
                onChanged: (value) {},
              ),
            ),
            _SettingsTile(
              icon: Icons.summarize_outlined,
              iconColor: AppColors.meridian,
              title: 'Daily Report Reminder',
              subtitle: 'Remind to submit daily data',
              isDark: isDark,
              trailing: Switch(
                value: true,
                activeColor: AppColors.primary,
                onChanged: (value) {},
              ),
            ),

            const SizedBox(height: 24),

            // App Section
            _SectionTitle(title: 'App', isDark: isDark),
            const SizedBox(height: 10),

            _SettingsTile(
              icon: Icons.info_outline,
              iconColor: AppColors.lightTextSecondary,
              title: 'App Version',
              subtitle: 'Solar Plant App v1.0.0',
              isDark: isDark,
              trailing: null,
            ),
            _SettingsTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: AppColors.lightTextSecondary,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              isDark: isDark,
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            GestureDetector(
              onTap: () => context.go('/login'),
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
                    const Icon(
                      Icons.logout,
                      color: AppColors.error,
                      size: 20,
                    ),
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
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionTitle({required this.title, required this.isDark});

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

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isDark;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(subtitle, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}