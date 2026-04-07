// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/daily_data_provider.dart';
import '../../widgets/app_button.dart';

class DailyEntryScreen extends ConsumerStatefulWidget {
  final String plantId;
  const DailyEntryScreen({super.key, required this.plantId});

  @override
  ConsumerState<DailyEntryScreen> createState() => _DailyEntryScreenState();
}

class _DailyEntryScreenState extends ConsumerState<DailyEntryScreen> {
  final List<String> _timeSlots = [
    '06:00', '07:00', '08:00', '09:00', '10:00', '11:00',
    '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00',
  ];

  final Map<String, Map<String, TextEditingController>> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (final time in _timeSlots) {
      _controllers[time] = {
        'mw': TextEditingController(),
        'mwh': TextEditingController(),
        'kv': TextEditingController(),
        'poa': TextEditingController(),
      };
    }
  }

  @override
  void dispose() {
    for (final timeMap in _controllers.values) {
      for (final c in timeMap.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  double _parse(String val) => double.tryParse(val) ?? 0.0;

  Future<void> _save() async {
    final notifier = ref.read(dailyDataNotifierProvider.notifier);
    bool hasError = false;

    for (final time in _timeSlots) {
      final c = _controllers[time]!;
      try {
        await notifier.saveHourlyReading(
          plantId: widget.plantId,
          time: time,
          mw: _parse(c['mw']!.text),
          mwh: _parse(c['mwh']!.text),
          kv: _parse(c['kv']!.text),
          poa: _parse(c['poa']!.text),
        );
      } catch (e) {
        hasError = true;
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hasError ? 'Some entries failed' : 'Data saved successfully'),
          backgroundColor: hasError ? AppColors.error : AppColors.success,
        ),
      );
      if (!hasError) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(dailyDataNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_ios),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Entry',
                          style: AppTextStyles.headingMedium(context)),
                      Text(
                        widget.plantId.toUpperCase(),
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Table Header
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: Text('Time',
                        style: AppTextStyles.labelText(context)
                            .copyWith(color: AppColors.primary)),
                  ),
                  Expanded(
                      child: Text('MW',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelText(context)
                              .copyWith(color: AppColors.primary))),
                  Expanded(
                      child: Text('MWh',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelText(context)
                              .copyWith(color: AppColors.primary))),
                  Expanded(
                      child: Text('kV',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelText(context)
                              .copyWith(color: AppColors.primary))),
                  Expanded(
                      child: Text('POA',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelText(context)
                              .copyWith(color: AppColors.primary))),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Rows
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _timeSlots.length,
                itemBuilder: (context, index) {
                  final time = _timeSlots[index];
                  final c = _controllers[time]!;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCardBg
                          : AppColors.lightCardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 52,
                          child: Text(time,
                              style: AppTextStyles.bodySmall(context)
                                  .copyWith(fontWeight: FontWeight.w500)),
                        ),
                        Expanded(child: _Field(controller: c['mw']!, isDark: isDark)),
                        Expanded(child: _Field(controller: c['mwh']!, isDark: isDark)),
                        Expanded(child: _Field(controller: c['kv']!, isDark: isDark)),
                        Expanded(child: _Field(controller: c['poa']!, isDark: isDark)),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Save Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton(
                text: 'Save Daily Data',
                onPressed: _save,
                isLoading: state.isLoading,
                width: double.infinity,
                icon: Icons.save_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;

  const _Field({required this.controller, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall(context),
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 1),
          ),
        ),
      ),
    );
  }
}