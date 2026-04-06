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
    return GestureDetector(
      onTap: () => context.push('/notifications'), // ✅ navigate
      child: Container(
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

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import '../../core/constants/app_colors.dart';
// import '../../core/constants/app_text_styles.dart';
// import '../../models/plant_model.dart';
// import '../../models/summary_model.dart';
// import '../../providers/plant_provider.dart';

// class DashboardScreen extends ConsumerWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final plantsAsync = ref.watch(plantsProvider);
//     final summaryAsync = ref.watch(summaryProvider);

//     return Scaffold(
//       body: SafeArea(
//         child: RefreshIndicator(
//           color: AppColors.primary,
//           onRefresh: () async {
//             ref.invalidate(plantsProvider);
//             ref.invalidate(summaryProvider);
//           },
//           child: ListView(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//             children: [
//               // Header
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Dashboard',
//                           style: AppTextStyles.headingLarge(context)),
//                       summaryAsync.when(
//                         data: (summary) => Text(
//                           summary?.date ?? '',
//                           style: AppTextStyles.bodySmall(context),
//                         ),
//                         loading: () => const SizedBox.shrink(),
//                         error: (_, __) => const SizedBox.shrink(),
//                       ),
//                     ],
//                   ),
//                   Container(
//                     width: 42,
//                     height: 42,
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Icon(
//                       Icons.notifications_outlined,
//                       color: AppColors.primary,
//                       size: 22,
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 20),

//               // Summary Card
//               summaryAsync.when(
//                 loading: () => const _SummaryShimmer(),
//                 error: (e, _) => _ErrorCard(message: e.toString()),
//                 data: (summary) => summary == null
//                     ? const SizedBox.shrink()
//                     : _SummaryCard(summary: summary, isDark: isDark),
//               ),

//               const SizedBox(height: 20),

//               // Plants Header
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text('Plants', style: AppTextStyles.headingSmall(context)),
//                   Text(
//                     'Tap for details',
//                     style: AppTextStyles.caption(context),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 12),

//               // Plants List
//               plantsAsync.when(
//                 loading: () => const _PlantsShimmer(),
//                 error: (e, _) => _ErrorCard(message: e.toString()),
//                 data: (plants) {
//                   if (plants.isEmpty) {
//                     return Center(
//                       child: Text('No plants found',
//                           style: AppTextStyles.bodyMedium(context)),
//                     );
//                   }
//                   return Column(
//                     children: plants
//                         .map((plant) => _PlantCard(
//                               plant: plant,
//                               isDark: isDark,
//                               onTap: () => context.push('/plant/${plant.id}'),
//                             ))
//                         .toList(),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SummaryCard extends StatelessWidget {
//   final SummaryModel summary;
//   final bool isDark;

//   const _SummaryCard({required this.summary, required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: AppColors.primary,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Today\'s Overview',
//                 style: AppTextStyles.bodyLarge(context).copyWith(
//                   color: Colors.white.withOpacity(0.85),
//                 ),
//               ),
//               Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.wb_sunny_outlined,
//                         color: Colors.white, size: 14),
//                     const SizedBox(width: 4),
//                     Text(
//                       summary.weatherCondition,
//                       style: AppTextStyles.caption(context)
//                           .copyWith(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _SummaryStatItem(
//                   label: 'Total MWh',
//                   value: '${summary.totalMWh}',
//                   unit: 'MWh',
//                 ),
//               ),
//               Expanded(
//                 child: _SummaryStatItem(
//                   label: 'Monthly',
//                   value: '${summary.monthlyMWh}',
//                   unit: 'MWh',
//                 ),
//               ),
//               Expanded(
//                 child: _SummaryStatItem(
//                   label: 'Irradiance',
//                   value: '${summary.irradiance}',
//                   unit: 'W/m²',
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: _SummaryStatItem(
//                   label: 'Temperature',
//                   value: '${summary.ambientTemp}',
//                   unit: '°C',
//                 ),
//               ),
//               Expanded(
//                 child: _SummaryStatItem(
//                   label: 'Wind Speed',
//                   value: '${summary.windSpeed}',
//                   unit: 'm/s',
//                 ),
//               ),
//               const Expanded(child: SizedBox()),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SummaryStatItem extends StatelessWidget {
//   final String label;
//   final String value;
//   final String unit;

//   const _SummaryStatItem({
//     required this.label,
//     required this.value,
//     required this.unit,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppTextStyles.caption(context).copyWith(
//             color: Colors.white.withOpacity(0.7),
//           ),
//         ),
//         const SizedBox(height: 2),
//         RichText(
//           text: TextSpan(
//             children: [
//               TextSpan(
//                 text: value,
//                 style: AppTextStyles.headingSmall(context).copyWith(
//                   color: Colors.white,
//                 ),
//               ),
//               TextSpan(
//                 text: ' $unit',
//                 style: AppTextStyles.caption(context).copyWith(
//                   color: Colors.white.withOpacity(0.7),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _PlantCard extends StatelessWidget {
//   final PlantModel plant;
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
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
//             width: 0.5,
//           ),
//         ),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 44,
//                   height: 44,
//                   decoration: BoxDecoration(
//                     color: plant.plantColor.withOpacity(0.12),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(
//                     Icons.solar_power,
//                     color: plant.plantColor,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         plant.name,
//                         style: AppTextStyles.bodyLarge(context).copyWith(
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       Text(
//                         '${plant.voltage.toStringAsFixed(0)} kV',
//                         style: AppTextStyles.caption(context),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Status Badge
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: plant.hasFault
//                         ? AppColors.error.withOpacity(0.12)
//                         : AppColors.success.withOpacity(0.12),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     plant.status,
//                     style: AppTextStyles.caption(context).copyWith(
//                       color: plant.hasFault
//                           ? AppColors.error
//                           : AppColors.success,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 14),
//             Row(
//               children: [
//                 Expanded(
//                   child: _PlantStat(
//                     label: 'Daily MWh',
//                     value: plant.dailyMWh.toStringAsFixed(1),
//                     color: plant.plantColor,
//                   ),
//                 ),
//                 Expanded(
//                   child: _PlantStat(
//                     label: 'Peak MW',
//                     value: plant.peakMW.toStringAsFixed(1),
//                     color: plant.plantColor,
//                   ),
//                 ),
//                 Expanded(
//                   child: _PlantStat(
//                     label: 'Capacity',
//                     value:
//                         '${(plant.capacityPercent * 100).toStringAsFixed(0)}%',
//                     color: plant.plantColor,
//                   ),
//                 ),
//                 Expanded(
//                   child: _PlantStat(
//                     label: 'POA',
//                     value: plant.totalPOA.toStringAsFixed(0),
//                     color: plant.plantColor,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             // Capacity Bar
//             ClipRRect(
//               borderRadius: BorderRadius.circular(4),
//               child: LinearProgressIndicator(
//                 value: plant.capacityPercent,
//                 backgroundColor: plant.plantColor.withOpacity(0.12),
//                 valueColor:
//                     AlwaysStoppedAnimation<Color>(plant.plantColor),
//                 minHeight: 4,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _PlantStat extends StatelessWidget {
//   final String label;
//   final String value;
//   final Color color;

//   const _PlantStat({
//     required this.label,
//     required this.value,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: AppTextStyles.bodyMedium(context).copyWith(
//             fontWeight: FontWeight.w600,
//             color: color,
//           ),
//         ),
//         Text(label, style: AppTextStyles.caption(context)),
//       ],
//     );
//   }
// }

// // Loading shimmer placeholders
// class _SummaryShimmer extends StatelessWidget {
//   const _SummaryShimmer();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 160,
//       decoration: BoxDecoration(
//         color: AppColors.primary.withOpacity(0.3),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: const Center(
//         child: CircularProgressIndicator(color: Colors.white),
//       ),
//     );
//   }
// }

// class _PlantsShimmer extends StatelessWidget {
//   const _PlantsShimmer();

//   @override
//   Widget build(BuildContext context) {
//     return const Center(
//       child: CircularProgressIndicator(color: AppColors.primary),
//     );
//   }
// }

// class _ErrorCard extends StatelessWidget {
//   final String message;

//   const _ErrorCard({required this.message});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.error.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.error.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.error_outline, color: AppColors.error),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(message,
//                 style: AppTextStyles.bodySmall(context)
//                     .copyWith(color: AppColors.error)),
//           ),
//         ],
//       ),
//     );
//   }
// }