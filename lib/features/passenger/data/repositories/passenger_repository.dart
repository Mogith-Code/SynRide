import '../../../../core/data/demo_fleet.dart';
import '../../../conductor/data/repositories/ticket_repository.dart';
import '../models/bus_model.dart';
import '../models/route_model.dart';
import '../models/recommendation_model.dart';

class PassengerRepository {
  PassengerRepository({TicketRepository? tickets})
      : _tickets = tickets ?? TicketRepository.instance;

  final TicketRepository _tickets;

  final List<RouteModel> _mockRoutes = [
    RouteModel(
      routeId: 'R-138',
      routeNumber: 'Route 138',
      routeName: 'Pettah - Maharagama',
      origin: 'Pettah Fort',
      destination: 'Maharagama Depot',
      totalStops: 18,
      frequencyMinutes: 5,
      baseFare: 80.0,
      activeBusesCount: 14,
      distanceKm: '18.4 km',
    ),
    RouteModel(
      routeId: 'R-100',
      routeNumber: 'Route 100',
      routeName: 'Panadura - Colombo Fort',
      origin: 'Panadura Station',
      destination: 'Colombo Fort',
      totalStops: 24,
      frequencyMinutes: 8,
      baseFare: 110.0,
      activeBusesCount: 10,
      distanceKm: '27.2 km',
    ),
  ];

  final List<RecommendationModel> _mockRecommendations = [
    RecommendationModel(
      recommendationId: 'REC-01',
      title: 'Kelani Valley Commuter Line',
      description: 'Avoid Route 100 severe congestion (52/54 full). Take Express Train from Nugegoda Station.',
      mode: TransportMode.train,
      primaryRouteNumber: 'Route 100',
      alternativeRouteName: 'Kelani Valley Railway (Train #9142)',
      totalDurationMinutes: 18,
      timeSavedMinutes: 14,
      crowdStatus: 'Low',
      fareAmount: 60.00,
      transferInstructions: 'Walk 120m to Nugegoda Platform 1 -> Board Colombo Fort bound Train at 08:42 AM.',
      isRecommended: true,
    ),
    RecommendationModel(
      recommendationId: 'REC-02',
      title: 'Multimodal Express Bus 138/1',
      description: 'Air-Conditioned Express Bypass via Marine Drive.',
      mode: TransportMode.expressBus,
      primaryRouteNumber: 'Route 177',
      alternativeRouteName: 'Route 138/1 Highway Shuttle',
      totalDurationMinutes: 22,
      timeSavedMinutes: 9,
      crowdStatus: 'Moderate',
      fareAmount: 180.00,
      transferInstructions: 'Board at Rajagiriya Express Bay.',
      isRecommended: false,
    ),
  ];

  List<RouteModel> get routes => List.unmodifiable(_mockRoutes);
  List<RecommendationModel> get recommendations =>
      List.unmodifiable(_mockRecommendations);

  /// The fleet, with the bus a conductor is operating showing the passenger
  /// count that conductor last synced.
  List<BusModel> get liveBuses => [
        for (final bus in demoFleet)
          if (_tickets.publishedCountFor(bus.busId) case final int onBoard)
            bus.copyWith(
              currentOccupancy: onBoard,
              nextStop: _tickets.activeShift.nextStop,
            )
          else
            bus,
      ];

  /// Buses ordered from best to worst choice, see [recommendationScore].
  List<BusModel> get rankedBuses => liveBuses
    ..sort((a, b) => recommendationScore(b).compareTo(recommendationScore(a)));

  /// Score out of 100: sooner, emptier and punctual buses rank higher.
  static int recommendationScore(BusModel bus) => (100 -
          bus.predictedEtaMinutes * 1.5 -
          bus.occupancyPercent * 0.2 -
          bus.delayMinutes * 2)
      .round()
      .clamp(0, 100);

  // Search live buses by number, route or stop
  List<BusModel> searchBuses(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return liveBuses;
    return liveBuses
        .where((b) =>
            b.busId.toLowerCase().contains(q) ||
            b.routeNumber.toLowerCase().contains(q) ||
            b.routeName.toLowerCase().contains(q) ||
            b.stops.any((stop) => stop.toLowerCase().contains(q)))
        .toList();
  }

  // Filter buses with available seating
  List<BusModel> getBusesWithSeats() =>
      liveBuses.where((b) => b.hasAvailableSeats).toList();

  /// The bus with [busId], or the first bus when a screen is opened directly
  /// (for example from a web address) without one.
  BusModel getBusById(String? busId) {
    final buses = liveBuses;
    return buses.firstWhere((b) => b.busId == busId,
        orElse: () => buses.first);
  }
}
