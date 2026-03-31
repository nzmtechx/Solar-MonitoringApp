// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../core/constants/app_colors.dart';
// import '../../core/constants/app_text_styles.dart';

// // ─── Mock Data Model ───────────────────────────────────────────────
// class PlantData {
//   final String name;
//   final Color color;
//   final double activeMW;
//   final double dailyMWh;
//   final double voltage;
//   final double capacityPercent;
//   final bool hasFault;

//   const PlantData({
//     required this.name,
//     required this.color,
//     required this.activeMW,
//     required this.dailyMWh,
//     required this.voltage,
//     required this.capacityPercent,
//     required this.hasFault,
//   });
// }

// final List<PlantData> mockPlants = [
//   PlantData(
//     name: 'Helios',
//     color: AppColors.helios,
//     activeMW: 18.4,
//     dailyMWh: 19.2,
//     voltage: 132,
//     capacityPercent: 0.78,
//     hasFault: false,
//   ),
//   PlantData(
//     name: 'Meridian',
//     color: AppColors.meridian,
//     activeMW: 14.1,
//     dailyMWh: 15.8,
//     voltage: 132,
//     capacityPercent: 0.60,
//     hasFault: true,
//   ),
//   PlantData(
//     name: 'HNDS',
//     color: AppColors.hnds,
//     activeMW: 13.6,
//     dailyMWh: 13.6,
//     voltage: 132,
//     capacityPercent: 0.54,
//     hasFault: false,
//   ),
// ];

// // ─── Main Screen ───────────────────────────────────────────────────
// class DashboardScreen extends ConsumerWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final now = DateTime.now();
//     final dateStr =
//         '${_weekday(now.weekday)}, ${now.day} ${_month(now.month)} ${now.year}';

//     // ── Scaffold sirf body — navbar MainShell se aati hai ──
//     return Scaffold(
//       backgroundColor:
//           isDark ? AppColors.darkBackground : AppColors.lightBackground,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _DashboardHeader(isDark: isDark, dateStr: dateStr),
//               const SizedBox(height: 20),
//               _SummaryRow(isDark: isDark),
//               const SizedBox(height: 14),
//               _WeatherStrip(isDark: isDark),
//               const SizedBox(height: 18),
//               _SectionTitle(
//                 title: 'Plant Overview',
//                 onSeeAll: () => context.push('/plant/all'),
//               ),
//               const SizedBox(height: 10),
//               ...mockPlants.map(
//                 (plant) => Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: _PlantCard(
//                     plant: plant,
//                     isDark: isDark,
//                     onTap: () => context.push('/plant/${plant.name.toLowerCase()}'),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   String _weekday(int d) =>
//       ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d - 1];
//   String _month(int m) => [
//         'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//         'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//       ][m - 1];
// }

// // ─── Header ───────────────────────────────────────────────────────
// class _DashboardHeader extends StatelessWidget {
//   final bool isDark;
//   final String dateStr;
//   const _DashboardHeader({required this.isDark, required this.dateStr});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Dashboard', style: AppTextStyles.headingLarge(context)),
//             const SizedBox(height: 2),
//             Text(dateStr, style: AppTextStyles.bodySmall(context)),
//           ],
//         ),
//         _NotificationBell(isDark: isDark),
//       ],
//     );
//   }
// }

// class _NotificationBell extends StatelessWidget {
//   final bool isDark;
//   const _NotificationBell({required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 40,
//       height: 40,
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkCardBg : AppColors.lightSurface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
//         ),
//       ),
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Icon(Icons.notifications_outlined, color: AppColors.primary, size: 20),
//           Positioned(
//             top: 8,
//             right: 8,
//             child: Container(
//               width: 8,
//               height: 8,
//               decoration: const BoxDecoration(
//                 color: AppColors.error,
//                 shape: BoxShape.circle,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─── Summary Row ──────────────────────────────────────────────────
// class _SummaryRow extends StatelessWidget {
//   final bool isDark;
//   const _SummaryRow({required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: _SummaryCard(
//             isDark: isDark,
//             label: "Today's Generation",
//             value: '48.6',
//             unit: 'MWh total',
//             valueColor: AppColors.primary,
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _SummaryCard(
//             isDark: isDark,
//             label: 'Monthly Progressive',
//             value: '612',
//             unit: 'MWh this month',
//             valueColor: AppColors.success,
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _SummaryCard extends StatelessWidget {
//   final bool isDark;
//   final String label;
//   final String value;
//   final String unit;
//   final Color valueColor;

//   const _SummaryCard({
//     required this.isDark,
//     required this.label,
//     required this.value,
//     required this.unit,
//     required this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label, style: AppTextStyles.labelText(context)),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w700,
//               color: valueColor,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(unit, style: AppTextStyles.caption(context)),
//         ],
//       ),
//     );
//   }
// }

// // ─── Weather Strip ────────────────────────────────────────────────
// class _WeatherStrip extends StatelessWidget {
//   final bool isDark;
//   const _WeatherStrip({required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     final items = [
//       {'icon': Icons.wb_sunny_outlined, 'label': 'Condition', 'value': 'Clear'},
//       {'icon': Icons.thermostat_outlined, 'label': 'Ambient', 'value': '32°C'},
//       {'icon': Icons.light_mode_outlined, 'label': 'Irradiance', 'value': '824 W/m²'},
//       {'icon': Icons.air_outlined, 'label': 'Wind', 'value': '3.2 m/s'},
//     ];

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: isDark
//             ? AppColors.darkSurface
//             : AppColors.primary.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isDark
//               ? AppColors.darkBorder
//               : AppColors.primary.withOpacity(0.18),
//         ),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: items.map((item) {
//           return Column(
//             children: [
//               Icon(item['icon'] as IconData,
//                   color: AppColors.primary, size: 20),
//               const SizedBox(height: 4),
//               Text(item['label'] as String,
//                   style: AppTextStyles.caption(context)),
//               const SizedBox(height: 2),
//               Text(
//                 item['value'] as String,
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: isDark
//                       ? AppColors.darkTextPrimary
//                       : AppColors.lightTextPrimary,
//                 ),
//               ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// // ─── Section Title ────────────────────────────────────────────────
// class _SectionTitle extends StatelessWidget {
//   final String title;
//   final VoidCallback onSeeAll;
//   const _SectionTitle({required this.title, required this.onSeeAll});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(title, style: AppTextStyles.headingSmall(context)),
//         GestureDetector(
//           onTap: onSeeAll,
//           child: Text(
//             'See All',
//             style: AppTextStyles.bodySmall(context)
//                 .copyWith(color: AppColors.primary),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ─── Plant Card ───────────────────────────────────────────────────
// class _PlantCard extends StatelessWidget {
//   final PlantData plant;
//   final bool isDark;
//   final VoidCallback onTap;

//   const _PlantCard({
//     required this.plant,
//     required this.isDark,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
//           ),
//         ),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 10,
//                       height: 10,
//                       decoration: BoxDecoration(
//                         color: plant.color,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Text(plant.name,
//                         style: AppTextStyles.headingSmall(context)),
//                   ],
//                 ),
//                 _StatusBadge(hasFault: plant.hasFault, isDark: isDark),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 _StatItem(
//                   label: 'Active Power',
//                   value: '${plant.activeMW.toStringAsFixed(1)} MW',
//                   valueColor: plant.color,
//                 ),
//                 _StatItem(
//                   label: 'Daily Gen',
//                   value: '${plant.dailyMWh.toStringAsFixed(1)} MWh',
//                 ),
//                 _StatItem(
//                   label: 'Voltage',
//                   value: '${plant.voltage.toInt()} kV',
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             ClipRRect(
//               borderRadius: BorderRadius.circular(4),
//               child: LinearProgressIndicator(
//                 value: plant.capacityPercent,
//                 minHeight: 4,
//                 backgroundColor:
//                     isDark ? AppColors.darkBorder : AppColors.lightBorder,
//                 valueColor: AlwaysStoppedAnimation<Color>(plant.color),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _StatusBadge extends StatelessWidget {
//   final bool hasFault;
//   final bool isDark;
//   const _StatusBadge({required this.hasFault, required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     final Color bg;
//     final Color fg;
//     final String label;

//     if (hasFault) {
//       label = 'Fault';
//       bg = isDark
//           ? AppColors.error.withOpacity(0.2)
//           : AppColors.error.withOpacity(0.1);
//       fg = AppColors.error;
//     } else {
//       label = 'Normal';
//       bg = isDark
//           ? AppColors.success.withOpacity(0.2)
//           : AppColors.success.withOpacity(0.1);
//       fg = AppColors.success;
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         label,
//         style: GoogleFonts.poppins(
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//           color: fg,
//         ),
//       ),
//     );
//   }
// }

// // ─── Stat Item ────────────────────────────────────────────────────
// class _StatItem extends StatelessWidget {
//   final String label;
//   final String value;
//   final Color? valueColor;

//   const _StatItem({
//     required this.label,
//     required this.value,
//     this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label, style: AppTextStyles.caption(context)),
//           const SizedBox(height: 2),
//           Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: valueColor ??
//                   (isDark
//                       ? AppColors.darkTextPrimary
//                       : AppColors.lightTextPrimary),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/plant_service.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final dateStr =
        '${_weekday(now.weekday)}, ${now.day} ${_month(now.month)} ${now.year}';

    final plantsAsync = ref.watch(plantsStreamProvider);
    final summaryAsync = ref.watch(summaryStreamProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              _DashboardHeader(isDark: isDark, dateStr: dateStr),
              const SizedBox(height: 20),

              // ── Summary Cards ────────────────────────────────────
              summaryAsync.when(
                data: (summary) => _SummaryRow(
                  isDark: isDark,
                  totalMWh: summary.totalMWh,
                  monthlyMWh: summary.monthlyMWh,
                ),
                loading: () => _SummaryRowSkeleton(isDark: isDark),
                error: (_, __) => _SummaryRow(
                  isDark: isDark,
                  totalMWh: 0,
                  monthlyMWh: 0,
                ),
              ),
              const SizedBox(height: 14),

              // ── Weather Strip ────────────────────────────────────
              summaryAsync.when(
                data: (summary) => _WeatherStrip(
                  isDark: isDark,
                  condition: summary.weatherCondition,
                  temp: summary.ambientTemp,
                  irradiance: summary.irradiance,
                  wind: summary.windSpeed,
                ),
                loading: () => _WeatherStripSkeleton(isDark: isDark),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 18),

              // ── Plants Section ───────────────────────────────────
              _SectionTitle(
                title: 'Plant Overview',
                onSeeAll: () {},
              ),
              const SizedBox(height: 10),

              plantsAsync.when(
                data: (plants) => Column(
                  children: plants
                      .map((plant) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _PlantCard(
                              plant: plant,
                              isDark: isDark,
                              onTap: () =>
                                  context.push('/plant/${plant.id}'),
                            ),
                          ))
                      .toList(),
                ),
                loading: () => Column(
                  children: List.generate(
                    3,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PlantCardSkeleton(isDark: isDark),
                    ),
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Error loading plants: $e',
                    style: AppTextStyles.bodyMedium(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _weekday(int d) =>
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d - 1];
  String _month(int m) => [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m - 1];
}

// ─── Header ───────────────────────────────────────────────────────
class _DashboardHeader extends StatelessWidget {
  final bool isDark;
  final String dateStr;
  const _DashboardHeader({required this.isDark, required this.dateStr});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: AppTextStyles.headingLarge(context)),
            const SizedBox(height: 2),
            Text(dateStr, style: AppTextStyles.bodySmall(context)),
          ],
        ),
        _NotificationBell(isDark: isDark),
      ],
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final bool isDark;
  const _NotificationBell({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.notifications_outlined,
              color: AppColors.primary, size: 20),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final bool isDark;
  final double totalMWh;
  final double monthlyMWh;

  const _SummaryRow({
    required this.isDark,
    required this.totalMWh,
    required this.monthlyMWh,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            isDark: isDark,
            label: "Today's Generation",
            value: totalMWh.toStringAsFixed(1),
            unit: 'MWh total',
            valueColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            isDark: isDark,
            label: 'Monthly Progressive',
            value: monthlyMWh.toStringAsFixed(0),
            unit: 'MWh this month',
            valueColor: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _SummaryRowSkeleton extends StatelessWidget {
  final bool isDark;
  const _SummaryRowSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _SkeletonBox(isDark: isDark, height: 80)),
        const SizedBox(width: 10),
        Expanded(child: _SkeletonBox(isDark: isDark, height: 80)),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final bool isDark;
  final String label;
  final String value;
  final String unit;
  final Color valueColor;

  const _SummaryCard({
    required this.isDark,
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelText(context)),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(unit, style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}

// ─── Weather Strip ────────────────────────────────────────────────
class _WeatherStrip extends StatelessWidget {
  final bool isDark;
  final String condition;
  final double temp;
  final double irradiance;
  final double wind;

  const _WeatherStrip({
    required this.isDark,
    required this.condition,
    required this.temp,
    required this.irradiance,
    required this.wind,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'icon': Icons.wb_sunny_outlined,
        'label': 'Condition',
        'value': condition
      },
      {
        'icon': Icons.thermostat_outlined,
        'label': 'Ambient',
        'value': '${temp.toStringAsFixed(0)}°C'
      },
      {
        'icon': Icons.light_mode_outlined,
        'label': 'Irradiance',
        'value': '${irradiance.toStringAsFixed(0)} W/m²'
      },
      {
        'icon': Icons.air_outlined,
        'label': 'Wind',
        'value': '${wind.toStringAsFixed(1)} m/s'
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface
            : AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.primary.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: items.map((item) {
          return Column(
            children: [
              Icon(item['icon'] as IconData,
                  color: AppColors.primary, size: 20),
              const SizedBox(height: 4),
              Text(item['label'] as String,
                  style: AppTextStyles.caption(context)),
              const SizedBox(height: 2),
              Text(
                item['value'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _WeatherStripSkeleton extends StatelessWidget {
  final bool isDark;
  const _WeatherStripSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return _SkeletonBox(isDark: isDark, height: 70);
  }
}

// ─── Section Title ────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionTitle({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.headingSmall(context)),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See All',
            style: AppTextStyles.bodySmall(context)
                .copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

// ─── Plant Card ───────────────────────────────────────────────────
class _PlantCard extends StatelessWidget {
  final PlantModel plant;
  final bool isDark;
  final VoidCallback onTap;

  const _PlantCard({
    required this.plant,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                    const SizedBox(width: 10),
                    Text(plant.name,
                        style: AppTextStyles.headingSmall(context)),
                  ],
                ),
                _StatusBadge(hasFault: plant.hasFault, isDark: isDark),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatItem(
                  label: 'Active Power',
                  value: '${plant.peakMW.toStringAsFixed(1)} MW',
                  valueColor: plant.color,
                ),
                _StatItem(
                  label: 'Daily Gen',
                  value: '${plant.dailyMWh.toStringAsFixed(1)} MWh',
                ),
                _StatItem(
                  label: 'Voltage',
                  value: '${plant.voltage.toInt()} kV',
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: plant.capacityPercent,
                minHeight: 4,
                backgroundColor:
                    isDark ? AppColors.darkBorder : AppColors.lightBorder,
                valueColor:
                    AlwaysStoppedAnimation<Color>(plant.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlantCardSkeleton extends StatelessWidget {
  final bool isDark;
  const _PlantCardSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return _SkeletonBox(isDark: isDark, height: 120);
  }
}

class _StatusBadge extends StatelessWidget {
  final bool hasFault;
  final bool isDark;
  const _StatusBadge({required this.hasFault, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    if (hasFault) {
      label = 'Fault';
      bg = isDark
          ? AppColors.error.withOpacity(0.2)
          : AppColors.error.withOpacity(0.1);
      fg = AppColors.error;
    } else {
      label = 'Normal';
      bg = isDark
          ? AppColors.success.withOpacity(0.2)
          : AppColors.success.withOpacity(0.1);
      fg = AppColors.success;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption(context)),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ??
                  (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Skeleton Box ─────────────────────────────────────────────────
class _SkeletonBox extends StatelessWidget {
  final bool isDark;
  final double height;
  const _SkeletonBox({required this.isDark, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightBorder,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}