import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPlant = 'All Plants';
  String _selectedPeriod = 'Today';

  final List<String> _plants = [
    'All Plants',
    'Helios',
    'Meridian',
    'HNDS',
  ];

  final List<String> _periods = [
    'Today',
    'This Week',
    'This Month',
    'Custom',
  ];

  final List<Map<String, dynamic>> _reportTypes = [
    {
      'title': 'Daily Data Sheet',
      'subtitle': 'Hourly MW, MWh, kV readings',
      'icon': Icons.table_chart_outlined,
      'color': AppColors.primary,
    },
    {
      'title': 'Plant Statistics',
      'subtitle': 'PV generation, POA, temperature',
      'icon': Icons.bar_chart_outlined,
      'color': AppColors.meridian,
    },
    {
      'title': 'O&M Report',
      'subtitle': 'CM/PM tickets summary',
      'icon': Icons.build_outlined,
      'color': AppColors.hnds,
    },
    {
      'title': 'Production Summary',
      'subtitle': 'Hourly active power & POA chart',
      'icon': Icons.electric_bolt_outlined,
      'color': AppColors.success,
    },
    {
      'title': 'Monthly Energy',
      'subtitle': 'Progressive monthly MWh',
      'icon': Icons.calendar_month_outlined,
      'color': AppColors.error,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Reports', style: AppTextStyles.headingLarge(context)),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.download_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Filters Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Plant Filter
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCardBg
                            : AppColors.lightCardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                          width: 0.5,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedPlant,
                          isExpanded: true,
                          dropdownColor: isDark
                              ? AppColors.darkCardBg
                              : AppColors.lightCardBg,
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                          items: _plants.map((plant) {
                            return DropdownMenuItem(
                              value: plant,
                              child: Text(
                                plant,
                                style: AppTextStyles.bodySmall(context)
                                    .copyWith(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => _selectedPlant = value!),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Period Filter
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCardBg
                            : AppColors.lightCardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                          width: 0.5,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedPeriod,
                          isExpanded: true,
                          dropdownColor: isDark
                              ? AppColors.darkCardBg
                              : AppColors.lightCardBg,
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                          items: _periods.map((period) {
                            return DropdownMenuItem(
                              value: period,
                              child: Text(
                                period,
                                style: AppTextStyles.bodySmall(context)
                                    .copyWith(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => _selectedPeriod = value!),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Report Types List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Text(
                    'Select Report Type',
                    style: AppTextStyles.headingSmall(context),
                  ),
                  const SizedBox(height: 12),
                  ..._reportTypes.map((report) {
                    return _ReportTypeCard(
                      title: report['title'],
                      subtitle: report['subtitle'],
                      icon: report['icon'],
                      color: report['color'],
                      plant: _selectedPlant,
                      period: _selectedPeriod,
                      isDark: isDark,
                    );
                  }),

                  const SizedBox(height: 20),

                  // Recent Reports
                  Text(
                    'Recent Reports',
                    style: AppTextStyles.headingSmall(context),
                  ),
                  const SizedBox(height: 12),
                  _RecentReportTile(
                    title: 'Daily Data Sheet — Helios',
                    date: '24 Mar 2026',
                    size: '245 KB',
                    isDark: isDark,
                  ),
                  _RecentReportTile(
                    title: 'Plant Statistics — All Plants',
                    date: '24 Mar 2026',
                    size: '312 KB',
                    isDark: isDark,
                  ),
                  _RecentReportTile(
                    title: 'O&M Report — HNDS',
                    date: '23 Mar 2026',
                    size: '180 KB',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String plant;
  final String period;
  final bool isDark;

  const _ReportTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.plant,
    required this.period,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge(context).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySmall(context)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Generating $title...'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                icon: Icon(
                  Icons.remove_red_eye_outlined,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  size: 20,
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Downloading $title...'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                icon: Icon(
                  Icons.download_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentReportTile extends StatelessWidget {
  final String title;
  final String date;
  final String size;
  final bool isDark;

  const _RecentReportTile({
    required this.title,
    required this.date,
    required this.size,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            color: AppColors.error,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                Text(date, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          Text(size, style: AppTextStyles.caption(context)),
          const SizedBox(width: 8),
          Icon(
            Icons.download_outlined,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
            size: 18,
          ),
        ],
      ),
    );
  }
}