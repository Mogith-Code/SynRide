import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Crowding bands shared by the passenger, conductor and admin screens.
enum OccupancyLevel {
  low('Low', Color(0xFFDCFCE7), Color(0xFF15803D), Color(0xFF10B981)),
  medium('Medium', Color(0xFFFEF3C7), Color(0xFFD97706), Color(0xFFF59E0B)),
  high('High', Color(0xFFFEE2E2), Color(0xFFDC2626), Color(0xFFEF4444)),
  veryCrowded(
      'Very Crowded', Color(0xFFFEE2E2), Color(0xFFDC2626), Color(0xFFDC2626));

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
