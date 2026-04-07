// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';

enum PlantStatus { normal, fault, warning }

class StatusBadge extends StatelessWidget {
  final PlantStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    String label;

    switch (status) {
      case PlantStatus.normal:
        bg = AppColors.success.withOpacity(0.15);
        textColor = AppColors.success;
        label = 'Normal';
        break;
      case PlantStatus.fault:
        bg = AppColors.error.withOpacity(0.15);
        textColor = AppColors.error;
        label = 'Fault';
        break;
      case PlantStatus.warning:
        bg = AppColors.warning.withOpacity(0.15);
        textColor = AppColors.warning;
        label = 'Warning';
        break;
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
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}