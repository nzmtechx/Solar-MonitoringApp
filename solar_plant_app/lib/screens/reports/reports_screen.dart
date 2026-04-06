import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/pdf_service.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _selectedPlant = 'All Plants';
  String _selectedPeriod = 'Today';
  bool _isGenerating = false;

  final List<String> _plants = [
    'All Plants', 'Helios', 'Meridian', 'HNDS',
  ];

  final List<String> _periods = [
    'Today', 'This Week', 'This Month', 'Custom',
  ];

  // Plant name to Firestore ID
  String get _plantId {
    switch (_selectedPlant) {
      case 'Helios':   return 'helios';
      case 'Meridian': return 'meridian';
      case 'HNDS':     return 'hnds';
      default:         return 'all';
    }
  }

  final _pdfService = PdfService();

  // ── Generate + Action ────────────────────────────────────────
  Future<void> _handleReport(String title, {bool share = false}) async {
    setState(() => _isGenerating = true);

    try {
      File file;

      switch (title) {
        case 'Daily Data Sheet':
          if (_plantId == 'all') {
            _showSnack('Please select a specific plant', isError: true);
            return;
          }
          file = await _pdfService.generateDailyDataSheet(_plantId);
          break;
        case 'Plant Statistics':
          if (_plantId == 'all') {
            _showSnack('Please select a specific plant', isError: true);
            return;
          }
          file = await _pdfService.generatePlantStatistics(_plantId);
          break;
        case 'O&M Report':
          file = await _pdfService.generateOmReport(_plantId);
          break;
        case 'Production Summary':
          file = await _pdfService.generateProductionSummary(_plantId);
          break;
        case 'Monthly Energy':
          file = await _pdfService.generateMonthlyEnergy(_plantId);
          break;
        default:
          return;
      }

      if (share) {
        await _pdfService.shareFile(file);
      } else {
        await _pdfService.previewPdf(file);
      }

      _showSnack('$title ready!');
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  final List<Map<String, dynamic>> _reportTypes = [
    {
      'title': 'Daily Data Sheet',
      'subtitle': 'Hourly MW, MWh, kV readings',
      'icon': Icons.table_chart_outlined,
      'color': AppColors.primary,
      'needsPlant': true,
    },
    {
      'title': 'Plant Statistics',
      'subtitle': 'PV generation, POA, capacity',
      'icon': Icons.bar_chart_outlined,
      'color': AppColors.meridian,
      'needsPlant': true,
    },
    {
      'title': 'O&M Report',
      'subtitle': 'CM/PM tickets summary',
      'icon': Icons.build_outlined,
      'color': AppColors.hnds,
      'needsPlant': false,
    },
    {
      'title': 'Production Summary',
      'subtitle': 'All plants daily generation',
      'icon': Icons.electric_bolt_outlined,
      'color': AppColors.success,
      'needsPlant': false,
    },
    {
      'title': 'Monthly Energy',
      'subtitle': 'Progressive monthly MWh',
      'icon': Icons.calendar_month_outlined,
      'color': AppColors.error,
      'needsPlant': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Text('Reports',
                      style: AppTextStyles.headingLarge(context)),
                ),

                const SizedBox(height: 16),

                // ── Filters ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DropdownFilter(
                          value: _selectedPlant,
                          items: _plants,
                          isDark: isDark,
                          onChanged: (v) =>
                              setState(() => _selectedPlant = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DropdownFilter(
                          value: _selectedPeriod,
                          items: _periods,
                          isDark: isDark,
                          onChanged: (v) =>
                              setState(() => _selectedPeriod = v!),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Report List ───────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Text('Select Report Type',
                          style: AppTextStyles.headingSmall(context)),
                      const SizedBox(height: 12),

                      ..._reportTypes.map((report) {
                        final needsPlant =
                            report['needsPlant'] as bool;
                        final plantSelected = _plantId != 'all';

                        return _ReportTypeCard(
                          title: report['title'],
                          subtitle: report['subtitle'],
                          icon: report['icon'],
                          color: report['color'],
                          isDark: isDark,
                          // Show hint if plant needed but not selected
                          hint: needsPlant && !plantSelected
                              ? 'Select a plant first'
                              : null,
                          onPreview: () =>
                              _handleReport(report['title']),
                          onDownload: () => _handleReport(
                              report['title'],
                              share: true),
                        );
                      }),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),

            // ── Loading overlay ───────────────────────────────
            if (_isGenerating)
              Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                          color: AppColors.primary),
                      SizedBox(height: 16),
                      Text(
                        'Generating PDF...',
                        style: TextStyle(
                            color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Dropdown Filter ──────────────────────────────────────────────
class _DropdownFilter extends StatelessWidget {
  final String value;
  final List<String> items;
  final bool isDark;
  final ValueChanged<String?> onChanged;

  const _DropdownFilter({
    required this.value,
    required this.items,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor:
              isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─── Report Type Card ─────────────────────────────────────────────
class _ReportTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;
  final String? hint;
  final VoidCallback onPreview;
  final VoidCallback onDownload;

  const _ReportTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onPreview,
    required this.onDownload,
    this.hint,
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
      child: Column(
        children: [
          Row(
            children: [
              // Icon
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

              // Title + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyLarge(context)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: AppTextStyles.bodySmall(context)),
                  ],
                ),
              ),

              // Buttons
              Row(
                children: [
                  // Preview
                  IconButton(
                    onPressed: hint == null ? onPreview : null,
                    icon: Icon(
                      Icons.remove_red_eye_outlined,
                      color: hint == null
                          ? (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary)
                          : AppColors.lightBorder,
                      size: 20,
                    ),
                  ),
                  // Download/Share
                  IconButton(
                    onPressed: hint == null ? onDownload : null,
                    icon: Icon(
                      Icons.download_outlined,
                      color: hint == null
                          ? AppColors.primary
                          : AppColors.lightBorder,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Hint message
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 13,
                      color: AppColors.warning),
                  const SizedBox(width: 4),
                  Text(
                    hint!,
                    style: AppTextStyles.caption(context)
                        .copyWith(color: AppColors.warning),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}