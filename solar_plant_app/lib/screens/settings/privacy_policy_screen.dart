// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            //  Header 
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCardBg
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Privacy Policy',
                      style: AppTextStyles.headingLarge(context)),
                ],
              ),
            ),

            //  Content 
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  // Last updated
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Last updated: April 2026',
                          style: AppTextStyles.caption(context)
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _PolicySection(
                    isDark: isDark,
                    title: '1. Information We Collect',
                    content:
                        'We collect information you provide directly to us when you create an account, including your name, email address, and role within your organization. We also collect operational data from solar plants including power generation metrics, fault reports, and maintenance records.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '2. How We Use Your Information',
                    content:
                        'We use the information we collect to:\n\n• Provide, maintain, and improve our solar plant monitoring services\n• Send you technical alerts and fault notifications\n• Generate operational reports and analytics\n• Remind you to submit daily plant data\n• Ensure the security of your account',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '3. Data Storage & Security',
                    content:
                        'Your data is stored securely using Google Firebase infrastructure. We implement industry-standard security measures including encrypted data transmission, secure authentication, and access controls to protect your personal and operational information.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '4. Plant Data',
                    content:
                        'Operational data from your solar plants including hourly readings (MW, MWh, kV, POA), fault logs, and O&M tickets are stored securely and are only accessible to authorized users within your organization.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '5. Notifications',
                    content:
                        'With your permission, we may send you push notifications about plant faults, warnings, and daily report reminders. You can manage notification preferences at any time from the Settings screen.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '6. Data Sharing',
                    content:
                        'We do not sell, trade, or rent your personal information to third parties. Data may only be shared within your organization among authorized users who have been granted access by an administrator.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '7. Data Retention',
                    content:
                        'We retain your account information for as long as your account is active. Plant operational data including hourly readings and O&M reports are retained for a minimum of 12 months to support historical analysis and reporting.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '8. Your Rights',
                    content:
                        'You have the right to:\n\n• Access your personal data at any time\n• Update or correct your profile information\n• Request deletion of your account\n• Export your plant data in PDF format\n• Opt out of non-essential notifications',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '9. Changes to This Policy',
                    content:
                        'We may update this Privacy Policy from time to time. We will notify you of any significant changes through the app or via email. Continued use of the app after changes constitutes acceptance of the updated policy.',
                  ),

                  _PolicySection(
                    isDark: isDark,
                    title: '10. Contact Us',
                    content:
                        'If you have any questions about this Privacy Policy or how we handle your data, please contact your system administrator or reach out through the app\'s support channel.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//  Policy Section Card 
class _PolicySection extends StatelessWidget {
  final String title;
  final String content;
  final bool isDark;

  const _PolicySection({
    required this.title,
    required this.content,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.headingSmall(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Content
          Text(
            content,
            style: AppTextStyles.bodySmall(context).copyWith(
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}