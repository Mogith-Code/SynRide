import '../../../../core/utils/occupancy_level.dart';

enum OccupancyStatus { low, moderate, high, full }

class BusModel {
  final String busId;
  final String routeNumber;
  final String routeName;
  final int totalCapacity;
  final int currentOccupancy;
  final int predictedEtaMinutes;
  final String driverName;
  final String nextStop;
  final double distanceKm;
  final double speedKmh;
  final int delayMinutes;
  final bool isExpress;
  final bool isFavorite;
  final List<String> stops;
  final Map<String, int> stopOccupancies;

  const BusModel({
    required this.busId,
    required this.routeNumber,
    required this.routeName,
    required this.totalCapacity,
    required this.currentOccupancy,
    required this.predictedEtaMinutes,
    required this.driverName,
    required this.nextStop,
    required this.distanceKm,
    required this.speedKmh,
    required this.stops,
    this.stopOccupancies = const {},
    this.delayMinutes = 0,
    this.isExpress = false,
    this.isFavorite = false,
  });

  int get occupancyPercent =>
      totalCapacity > 0 ? (currentOccupancy / totalCapacity * 100).round() : 0;

  int get availableSeats =>
      (totalCapacity - currentOccupancy).clamp(0, totalCapacity);

  int get standingPassengers =>
      currentOccupancy > totalCapacity ? currentOccupancy - totalCapacity : 0;

  bool get hasAvailableSeats => availableSeats > 0;

  double get occupancyPercentage =>
      totalCapacity > 0 ? currentOccupancy / totalCapacity * 100 : 0.0;

  OccupancyStatus get status {
    if (occupancyPercentage < 50) return OccupancyStatus.low;
    if (occupancyPercentage < 80) return OccupancyStatus.moderate;
    if (occupancyPercentage < 100) return OccupancyStatus.high;
    return OccupancyStatus.full;
  }

  /// Chance (0-100) of finding a seat, taken from the share of free seats.
  int get seatPredictionScore => (100 - occupancyPercent).clamp(0, 100);

  /// The stop the bus most recently left.
  String get currentStop {
    final index = stops.indexOf(nextStop);
    return index > 0 ? stops[index - 1] : stops.first;
  }

  OccupancyLevel get occupancyLevel =>
      OccupancyLevel.fromPercent(occupancyPercent);

  String get occupancyLabel => '${occupancyLevel.label} $occupancyPercent%';

  bool get isDelayed => delayMinutes > 0;

  String get statusLabel {
    if (isDelayed) return 'Delayed';
    return predictedEtaMinutes <= 3 ? 'Approaching' : 'On Time';
  }

  BusModel copyWith({
    int? totalCapacity,
    int? currentOccupancy,
    String? nextStop,
  }) {
    return BusModel(
      busId: busId,
      routeNumber: routeNumber,
      routeName: routeName,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      currentOccupancy: currentOccupancy ?? this.currentOccupancy,
      predictedEtaMinutes: predictedEtaMinutes,
      driverName: driverName,
      nextStop: nextStop ?? this.nextStop,
      distanceKm: distanceKm,
      speedKmh: speedKmh,
      stops: stops,
      stopOccupancies: stopOccupancies,
      delayMinutes: delayMinutes,
      isExpress: isExpress,
      isFavorite: isFavorite,
    );
  }
}
