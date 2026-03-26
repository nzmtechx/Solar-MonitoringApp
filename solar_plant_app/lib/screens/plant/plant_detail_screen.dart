// lib/screens/plant/plant_detail_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

// ─── Models ────────────────────────────────────────────────────────
class HourlyEntry {
  final String time;
  final double mw;
  final double mwh;
  final double kv;
  final double poa;

  const HourlyEntry({
    required this.time,
    required this.mw,
    required this.mwh,
    required this.kv,
    required this.poa,
  });
}

class PlantDetail {
  final String id;
  final String name;
  final Color color;
  final bool hasFault;
  final double dailyMWh;
  final double peakMW;
  final double totalPOA;
  final double voltage;
  final List<HourlyEntry> hourly;

  const PlantDetail({
    required this.id,
    required this.name,
    required this.color,
    required this.hasFault,
    required this.dailyMWh,
    required this.peakMW,
    required this.totalPOA,
    required this.voltage,
    required this.hourly,
  });

  double get maxMW => hourly.map((e) => e.mw).reduce((a, b) => a > b ? a : b);
  double get minMW => hourly.map((e) => e.mw).reduce((a, b) => a < b ? a : b);
  double get avgMW {
    final sum = hourly.fold(0.0, (acc, e) => acc + e.mw);
    return sum / hourly.length;
  }
}

// ─── Mock Data ─────────────────────────────────────────────────────
final Map<String, PlantDetail> mockPlantDetails = {
  'helios': PlantDetail(
    id: 'helios',
    name: 'Helios',
    color: AppColors.helios,
    hasFault: false,
    dailyMWh: 19.2,
    peakMW: 21.4,
    totalPOA: 5820,
    voltage: 132,
    hourly: const [
      HourlyEntry(time: '06:00', mw: 2.1,  mwh: 2.1,  kv: 132, poa: 80),
      HourlyEntry(time: '07:00', mw: 8.4,  mwh: 8.4,  kv: 132, poa: 320),
      HourlyEntry(time: '08:00', mw: 14.2, mwh: 14.2, kv: 132, poa: 540),
      HourlyEntry(time: '09:00', mw: 18.6, mwh: 18.6, kv: 132, poa: 710),
      HourlyEntry(time: '10:00', mw: 21.4, mwh: 21.4, kv: 132, poa: 824),
      HourlyEntry(time: '11:00', mw: 20.8, mwh: 20.8, kv: 132, poa: 800),
      HourlyEntry(time: '12:00', mw: 19.2, mwh: 19.2, kv: 132, poa: 740),
      HourlyEntry(time: '13:00', mw: 17.4, mwh: 17.4, kv: 132, poa: 670),
      HourlyEntry(time: '14:00', mw: 14.8, mwh: 14.8, kv: 132, poa: 560),
      HourlyEntry(time: '15:00', mw: 10.2, mwh: 10.2, kv: 132, poa: 390),
      HourlyEntry(time: '16:00', mw: 5.6,  mwh: 5.6,  kv: 132, poa: 210),
      HourlyEntry(time: '17:00', mw: 2.1,  mwh: 2.1,  kv: 132, poa: 80),
      HourlyEntry(time: '18:00', mw: 0.0,  mwh: 0.0,  kv: 132, poa: 0),
    ],
  ),
  'meridian': PlantDetail(
    id: 'meridian',
    name: 'Meridian',
    color: AppColors.meridian,
    hasFault: true,
    dailyMWh: 15.8,
    peakMW: 18.2,
    totalPOA: 5640,
    voltage: 132,
    hourly: const [
      HourlyEntry(time: '06:00', mw: 1.8,  mwh: 1.8,  kv: 132, poa: 75),
      HourlyEntry(time: '07:00', mw: 7.2,  mwh: 7.2,  kv: 132, poa: 310),
      HourlyEntry(time: '08:00', mw: 12.4, mwh: 12.4, kv: 132, poa: 520),
      HourlyEntry(time: '09:00', mw: 16.0, mwh: 16.0, kv: 132, poa: 690),
      HourlyEntry(time: '10:00', mw: 18.2, mwh: 18.2, kv: 132, poa: 810),
      HourlyEntry(time: '11:00', mw: 0.0,  mwh: 0.0,  kv: 132, poa: 790),
      HourlyEntry(time: '12:00', mw: 14.6, mwh: 14.6, kv: 132, poa: 720),
      HourlyEntry(time: '13:00', mw: 13.2, mwh: 13.2, kv: 132, poa: 650),
      HourlyEntry(time: '14:00', mw: 11.4, mwh: 11.4, kv: 132, poa: 540),
      HourlyEntry(time: '15:00', mw: 8.0,  mwh: 8.0,  kv: 132, poa: 370),
      HourlyEntry(time: '16:00', mw: 4.2,  mwh: 4.2,  kv: 132, poa: 190),
      HourlyEntry(time: '17:00', mw: 1.6,  mwh: 1.6,  kv: 132, poa: 70),
      HourlyEntry(time: '18:00', mw: 0.0,  mwh: 0.0,  kv: 132, poa: 0),
    ],
  ),
  'hnds': PlantDetail(
    id: 'hnds',
    name: 'HNDS',
    color: AppColors.hnds,
    hasFault: false,
    dailyMWh: 13.6,
    peakMW: 16.8,
    totalPOA: 5500,
    voltage: 132,
    hourly: const [
      HourlyEntry(time: '06:00', mw: 1.4,  mwh: 1.4,  kv: 132, poa: 70),
      HourlyEntry(time: '07:00', mw: 6.0,  mwh: 6.0,  kv: 132, poa: 295),
      HourlyEntry(time: '08:00', mw: 11.2, mwh: 11.2, kv: 132, poa: 510),
      HourlyEntry(time: '09:00', mw: 14.8, mwh: 14.8, kv: 132, poa: 680),
      HourlyEntry(time: '10:00', mw: 16.8, mwh: 16.8, kv: 132, poa: 800),
      HourlyEntry(time: '11:00', mw: 16.2, mwh: 16.2, kv: 132, poa: 780),
      HourlyEntry(time: '12:00', mw: 14.4, mwh: 14.4, kv: 132, poa: 710),
      HourlyEntry(time: '13:00', mw: 12.6, mwh: 12.6, kv: 132, poa: 640),
      HourlyEntry(time: '14:00', mw: 10.2, mwh: 10.2, kv: 132, poa: 520),
      HourlyEntry(time: '15:00', mw: 7.0,  mwh: 7.0,  kv: 132, poa: 360),
      HourlyEntry(time: '16:00', mw: 3.6,  mwh: 3.6,  kv: 132, poa: 180),
      HourlyEntry(time: '17:00', mw: 1.2,  mwh: 1.2,  kv: 132, poa: 65),
      HourlyEntry(time: '18:00', mw: 0.0,  mwh: 0.0,  kv: 132, poa: 0),
    ],
  ),
};

// ─── Tab Options ───────────────────────────────────────────────────
enum PlantTab { today, week, month }

// ─── Screen ────────────────────────────────────────────────────────
class PlantDetailScreen extends ConsumerStatefulWidget {
  final String plantId;
  const PlantDetailScreen({super.key, required this.plantId});

  @override
  ConsumerState<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends ConsumerState<PlantDetailScreen> {
  PlantTab _selectedTab = PlantTab.today;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final plant = mockPlantDetails[widget.plantId] ?? mockPlantDetails['helios']!;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ─────────────────────────────────────────
            _TopBar(plant: plant, isDark: isDark),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Tabs ──────────────────────────────────
                    _TabRow(
                      selected: _selectedTab,
                      onSelect: (t) => setState(() => _selectedTab = t),
                    ),
                    const SizedBox(height: 16),

                    // ── Stats Grid ────────────────────────────
                    _StatsGrid(plant: plant, isDark: isDark),
                    const SizedBox(height: 16),

                    // ── Chart ─────────────────────────────────
                    _ChartCard(plant: plant, isDark: isDark),
                    const SizedBox(height: 16),

                    // ── Min / Max / Avg ───────────────────────
                    _MinMaxAvgRow(plant: plant, isDark: isDark),
                    const SizedBox(height: 16),

                    // ── Hourly Table ──────────────────────────
                    _HourlyTable(plant: plant, isDark: isDark),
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

// ─── Top Bar ───────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final PlantDetail plant;
  final bool isDark;
  const _TopBar({required this.plant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardBg : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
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

          // Plant name
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: plant.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(plant.name, style: AppTextStyles.headingMedium(context)),
            ],
          ),

          const Spacer(),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: plant.hasFault
                  ? AppColors.error.withOpacity(isDark ? 0.2 : 0.1)
                  : AppColors.success.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              plant.hasFault ? 'Fault' : 'Normal',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: plant.hasFault ? AppColors.error : AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab Row ───────────────────────────────────────────────────────
class _TabRow extends StatelessWidget {
  final PlantTab selected;
  final ValueChanged<PlantTab> onSelect;
  const _TabRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [
      (PlantTab.today, 'Today'),
      (PlantTab.week, 'Week'),
      (PlantTab.month, 'Month'),
    ];
    return Row(
      children: tabs.map((t) {
        final isActive = t.$1 == selected;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onSelect(t.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder),
                ),
              ),
              child: Text(
                t.$2,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? Colors.white
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Stats Grid ────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final PlantDetail plant;
  final bool isDark;
  const _StatsGrid({required this.plant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('Daily Generation', '${plant.dailyMWh.toStringAsFixed(1)}', 'MWh', plant.color),
      ('Peak Power', '${plant.peakMW.toStringAsFixed(1)}', 'MW', AppColors.success),
      ('Total POA', '${plant.totalPOA.toStringAsFixed(0)}', 'W/m²', AppColors.warning),
      ('Voltage', '${plant.voltage.toInt()}', 'kV', isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      children: stats.map((s) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBg : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s.$1, style: AppTextStyles.caption(context)),
              const SizedBox(height: 4),
              Text(
                s.$2,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: s.$4,
                ),
              ),
              Text(s.$3, style: AppTextStyles.caption(context)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─── Chart Card ────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final PlantDetail plant;
  final bool isDark;
  const _ChartCard({required this.plant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chart header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Hourly Output',
                  style: AppTextStyles.headingSmall(context)),
              Row(
                children: [
                  _LegendDot(color: plant.color, label: 'MW'),
                  const SizedBox(width: 12),
                  _LegendDot(color: AppColors.warning, label: 'POA'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Chart
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    strokeWidth: 0.8,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (val, _) => Text(
                        val.toInt().toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: plant.color,
                        ),
                      ),
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (val, _) => Text(
                        val.toInt().toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 2,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= plant.hourly.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          plant.hourly[idx].time.substring(0, 2),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  // MW line
                  LineChartBarData(
                    spots: plant.hourly
                        .asMap()
                        .entries
                        .map((e) =>
                            FlSpot(e.key.toDouble(), e.value.mw))
                        .toList(),
                    isCurved: true,
                    color: plant.color,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: plant.color.withOpacity(0.08),
                    ),
                  ),
                  // POA line (scaled to MW range for dual-axis feel)
                  LineChartBarData(
                    spots: plant.hourly
                        .asMap()
                        .entries
                        .map((e) => FlSpot(
                            e.key.toDouble(), e.value.poa / 40))
                        .toList(),
                    isCurved: true,
                    color: AppColors.warning,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.warning.withOpacity(0.06),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}

// ─── Min / Max / Avg Row ───────────────────────────────────────────
class _MinMaxAvgRow extends StatelessWidget {
  final PlantDetail plant;
  final bool isDark;
  const _MinMaxAvgRow({required this.plant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MiniStatCard(
          isDark: isDark,
          label: 'Max MW',
          value: plant.maxMW.toStringAsFixed(1),
          color: AppColors.success,
        ),
        const SizedBox(width: 8),
        _MiniStatCard(
          isDark: isDark,
          label: 'Min MW',
          value: plant.minMW.toStringAsFixed(1),
          color: AppColors.error,
        ),
        const SizedBox(width: 8),
        _MiniStatCard(
          isDark: isDark,
          label: 'Avg MW',
          value: plant.avgMW.toStringAsFixed(1),
          color: plant.color,
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final bool isDark;
  final String label;
  final String value;
  final Color color;
  const _MiniStatCard({
    required this.isDark,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: AppTextStyles.caption(context)),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hourly Table ──────────────────────────────────────────────────
class _HourlyTable extends StatelessWidget {
  final PlantDetail plant;
  final bool isDark;
  const _HourlyTable({required this.plant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text('Hourly Data',
                style: AppTextStyles.headingSmall(context)),
          ),
          // Header row
          _TableRow(
            time: 'Time',
            mw: 'MW',
            mwh: 'MWh',
            kv: 'kV',
            isHeader: true,
            isDark: isDark,
            plantColor: plant.color,
          ),
          ...plant.hourly.map(
            (e) => _TableRow(
              time: e.time,
              mw: e.mw.toStringAsFixed(1),
              mwh: e.mwh.toStringAsFixed(1),
              kv: e.kv.toInt().toString(),
              isHeader: false,
              isDark: isDark,
              plantColor: plant.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final String time, mw, mwh, kv;
  final bool isHeader;
  final bool isDark;
  final Color plantColor;

  const _TableRow({
    required this.time,
    required this.mw,
    required this.mwh,
    required this.kv,
    required this.isHeader,
    required this.isDark,
    required this.plantColor,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: borderColor, width: 0.8),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              time,
              style: isHeader
                  ? AppTextStyles.labelText(context)
                  : AppTextStyles.bodySmall(context).copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
            ),
          ),
          Expanded(
            child: Text(
              mw,
              style: isHeader
                  ? AppTextStyles.labelText(context)
                  : GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: plantColor,
                    ),
            ),
          ),
          Expanded(
            child: Text(
              mwh,
              style: isHeader
                  ? AppTextStyles.labelText(context)
                  : AppTextStyles.bodySmall(context),
            ),
          ),
          Expanded(
            child: Text(
              kv,
              style: isHeader
                  ? AppTextStyles.labelText(context)
                  : AppTextStyles.bodySmall(context),
            ),
          ),
        ],
      ),
    );
  }
}