import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Crowding bands shared by the passenger, conductor and admin screens.
enum OccupancyLevel {
  low('Low', AppColors.successTint, AppColors.successText, AppColors.success),
  medium('Medium', AppColors.warningTint, AppColors.warningText, AppColors.warning),
  high('High', AppColors.dangerTint, AppColors.dangerText, AppColors.danger),
  veryCrowded(
      'Very Crowded', AppColors.dangerTint, AppColors.dangerText, AppColors.dangerText);

  const OccupancyLevel(
      this.label, this.background, this.foreground, this.barColor);

  final String label;
  final Color background;
  final Color foreground;
  final Color barColor;

  static OccupancyLevel fromPercent(int percent) {
    final ratio = percent / 100;
    if (ratio < AppConstants.occupancyLowThreshold) return low;
    if (ratio < AppConstants.occupancyMediumThreshold) return medium;
    if (ratio < AppConstants.occupancyHighThreshold) return high;
    return veryCrowded;
  }
}
