import '../../../../core/utils/occupancy_level.dart';

class BusShiftModel {
  final String shiftId;
  final String busId;
  final String routeNumber;
  final String routeName;
  final String conductorId;
  final String conductorName;
  final int totalCapacity;
  final int currentOccupancy;
  final int currentStopIndex;
  final List<String> stops;
  final DateTime startTime;
  final bool isActive;
  final double totalRevenue;
  final int totalTicketsIssued;
  final int boardedCount;
  final int exitedCount;
  final int tripNumber;

  BusShiftModel({
    required this.shiftId,
    required this.busId,
    required this.routeNumber,
    required this.routeName,
    required this.conductorId,
    required this.conductorName,
    required this.totalCapacity,
    required this.currentOccupancy,
    required this.currentStopIndex,
    required this.stops,
    required this.startTime,
    this.isActive = true,
    this.totalRevenue = 0.0,
    this.totalTicketsIssued = 0,
    this.boardedCount = 0,
    this.exitedCount = 0,
    this.tripNumber = 1,
  });

  String get currentStop => stops.isNotEmpty && currentStopIndex < stops.length
      ? stops[currentStopIndex]
      : 'Depot';

  String get nextStop => stops.isNotEmpty && currentStopIndex + 1 < stops.length
      ? stops[currentStopIndex + 1]
      : 'Terminal Destination';

  double get occupancyPercentage =>
      totalCapacity > 0 ? (currentOccupancy / totalCapacity) * 100 : 0.0;

  int get occupancyPercent => occupancyPercentage.round();

  OccupancyLevel get occupancyLevel =>
      OccupancyLevel.fromPercent(occupancyPercent);

  bool get isAtFinalStop => currentStopIndex >= stops.length - 1;

  int get stopsReached => currentStopIndex + 1;

  int get progressPercent =>
      stops.isEmpty ? 0 : (stopsReached / stops.length * 100).round();

  /// Timetabled time (HH:mm) for a stop: first stop 07:30, then every 18 min.
  String scheduledTimeAt(int stopIndex) {
    final minutes = 7 * 60 + 30 + stopIndex * 18;
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(minutes ~/ 60)}:${pad(minutes % 60)}';
  }

  Map<String, dynamic> toJson() => {
        'shiftId': shiftId,
        'busId': busId,
        'routeNumber': routeNumber,
        'routeName': routeName,
        'conductorId': conductorId,
        'conductorName': conductorName,
        'totalCapacity': totalCapacity,
        'currentOccupancy': currentOccupancy,
        'currentStopIndex': currentStopIndex,
        'stops': stops,
        'startTime': startTime.toIso8601String(),
        'isActive': isActive,
        'totalRevenue': totalRevenue,
        'totalTicketsIssued': totalTicketsIssued,
        'boardedCount': boardedCount,
        'exitedCount': exitedCount,
        'tripNumber': tripNumber,
      };

  factory BusShiftModel.fromJson(Map<String, dynamic> json) => BusShiftModel(
        shiftId: json['shiftId'] as String,
        busId: json['busId'] as String,
        routeNumber: json['routeNumber'] as String,
        routeName: json['routeName'] as String,
        conductorId: json['conductorId'] as String,
        conductorName: json['conductorName'] as String,
        totalCapacity: json['totalCapacity'] as int,
        currentOccupancy: json['currentOccupancy'] as int,
        currentStopIndex: json['currentStopIndex'] as int,
        stops: (json['stops'] as List).cast<String>(),
        startTime: DateTime.parse(json['startTime'] as String),
        isActive: json['isActive'] as bool,
        totalRevenue: (json['totalRevenue'] as num).toDouble(),
        totalTicketsIssued: json['totalTicketsIssued'] as int,
        boardedCount: json['boardedCount'] as int,
        exitedCount: json['exitedCount'] as int,
        tripNumber: json['tripNumber'] as int,
      );

  BusShiftModel copyWith({
    String? shiftId,
    String? busId,
    String? routeNumber,
    String? routeName,
    String? conductorId,
    String? conductorName,
    int? totalCapacity,
    int? currentOccupancy,
    int? currentStopIndex,
    List<String>? stops,
    DateTime? startTime,
    bool? isActive,
    double? totalRevenue,
    int? totalTicketsIssued,
    int? boardedCount,
    int? exitedCount,
  }) {
    return BusShiftModel(
      shiftId: shiftId ?? this.shiftId,
      busId: busId ?? this.busId,
      routeNumber: routeNumber ?? this.routeNumber,
      routeName: routeName ?? this.routeName,
      conductorId: conductorId ?? this.conductorId,
      conductorName: conductorName ?? this.conductorName,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      currentOccupancy: currentOccupancy ?? this.currentOccupancy,
      currentStopIndex: currentStopIndex ?? this.currentStopIndex,
      stops: stops ?? this.stops,
      startTime: startTime ?? this.startTime,
      isActive: isActive ?? this.isActive,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalTicketsIssued: totalTicketsIssued ?? this.totalTicketsIssued,
      boardedCount: boardedCount ?? this.boardedCount,
      exitedCount: exitedCount ?? this.exitedCount,
      tripNumber: tripNumber,
    );
  }
}
