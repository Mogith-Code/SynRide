import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/data/demo_fleet.dart';
import '../../../passenger/data/models/bus_model.dart';
import '../models/bus_shift_model.dart';
import '../models/ticket_model.dart';

/// Holds the conductor's shift and tickets, and keeps them on the device.
///
/// Every screen must use [instance]; separate copies would each have their own
/// tickets and passenger count.
class TicketRepository extends ChangeNotifier {
  TicketRepository() {
    _seedDemoShift();
  }

  static TicketRepository instance = TicketRepository();

  static const _storageKey = 'conductor_state_v1';
  static const demoConductorId = 'CND-2045';
  static const demoConductorName = 'Renujaan R';

  late BusShiftModel _activeShift;
  final List<TicketModel> _tickets = []; // newest first
  bool _isOnline = true;
  int _nextTicketNumber = 1001;

  /// Passenger count last sent while online. Passengers keep seeing this value
  /// while the conductor is offline.
  late int _publishedCount;

  BusShiftModel get activeShift => _activeShift;
  bool get isOnline => _isOnline;

  /// Tickets issued during the current shift.
  List<TicketModel> get tickets => List.unmodifiable(
      _tickets.where((t) => t.shiftId == _activeShift.shiftId));

  /// Unsynced tickets, including any left over from an earlier shift.
  List<TicketModel> get pendingTickets =>
      List.unmodifiable(_tickets.where((t) => !t.isSynced));

  /// Live passenger count for [busId], or null if no conductor is running it.
  int? publishedCountFor(String busId) =>
      _activeShift.isActive && _activeShift.busId == busId
          ? _publishedCount
          : null;

  void _seedDemoShift() {
    final bus = demoFleet.first;
    final now = DateTime.now();
    const seeds = [
      ('Adult', 25.0, 2),
      ('Student', 12.0, 1),
      ('Adult', 25.0, 1),
      ('Senior', 10.0, 1),
      ('Child', 15.0, 2),
      ('Adult', 25.0, 3),
      ('Adult', 25.0, 2),
      ('Student', 12.0, 2),
      ('Adult', 25.0, 4),
      ('Student', 12.0, 1),
      ('Adult', 25.0, 1),
    ];

    var boarded = 0;
    var revenue = 0.0;
    for (var i = 0; i < seeds.length; i++) {
      final (type, price, count) = seeds[i];
      final originIndex = i * 3 ~/ seeds.length;
      boarded += count;
      revenue += price * count;
      _tickets.insert(
        0,
        TicketModel(
          ticketId: 'TCK-$_nextTicketNumber',
          ticketNumber: 'SR-177-$_nextTicketNumber',
          shiftId: 'SHIFT-DEMO',
          busId: bus.busId,
          routeNumber: bus.routeNumber,
          conductorId: demoConductorId,
          originStop: bus.stops[originIndex],
          destinationStop: bus.stops[originIndex + 2],
          passengerType: type,
          paymentMethod: i.isEven ? 'Cash' : 'SyncPass QR',
          fareAmount: price * count,
          passengerCount: count,
          issuedAt: now.subtract(Duration(minutes: 5 * (seeds.length - i))),
          isSynced: true,
        ),
      );
      _nextTicketNumber++;
    }

    _activeShift = BusShiftModel(
      shiftId: 'SHIFT-DEMO',
      busId: bus.busId,
      routeNumber: bus.routeNumber,
      routeName: bus.routeName,
      conductorId: demoConductorId,
      conductorName: demoConductorName,
      totalCapacity: bus.totalCapacity,
      currentOccupancy: bus.currentOccupancy,
      currentStopIndex: 2,
      stops: bus.stops,
      startTime: now.subtract(const Duration(hours: 1)),
      totalRevenue: revenue,
      totalTicketsIssued: seeds.length,
      boardedCount: boarded,
      exitedCount: boarded - bus.currentOccupancy,
      tripNumber: 3,
    );
    _publishedCount = bus.currentOccupancy;
  }

  /// Restores the state saved on this device, if there is any.
  Future<void> load() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (e) {
      // Without storage the app still works, it just forgets on restart.
      debugPrint('Device storage is not available: $e');
      return;
    }
    final saved = prefs.getString(_storageKey);
    if (saved == null) return;
    try {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      final shift =
          BusShiftModel.fromJson(json['shift'] as Map<String, dynamic>);
      final tickets = [
        for (final t in json['tickets'] as List)
          TicketModel.fromJson(t as Map<String, dynamic>),
      ];
      final nextTicketNumber = json['nextTicketNumber'] as int;
      final publishedCount = json['publishedCount'] as int;
      final isOnline = json['isOnline'] as bool;

      _activeShift = shift;
      _tickets
        ..clear()
        ..addAll(tickets);
      _nextTicketNumber = nextTicketNumber;
      _publishedCount = publishedCount;
      _isOnline = isOnline;
      notifyListeners();
    } catch (e) {
      // Keep the unreadable copy so unsynced tickets can still be recovered.
      await prefs.setString('${_storageKey}_unreadable', saved);
      debugPrint('Could not read the saved conductor state: $e');
    }
  }

  Future<void> _save() async {
    final state = jsonEncode({
      'shift': _activeShift.toJson(),
      'tickets': [for (final t in _tickets) t.toJson()],
      'nextTicketNumber': _nextTicketNumber,
      'publishedCount': _publishedCount,
      'isOnline': _isOnline,
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, state);
    } catch (e) {
      debugPrint('Could not save the conductor state: $e');
    }
  }

  Future<void> _changed() {
    if (_isOnline) _publishedCount = _activeShift.currentOccupancy;
    notifyListeners();
    return _save();
  }

  Future<void> setOnlineStatus(bool online) {
    _isOnline = online;
    return _changed();
  }

  /// Issues a ticket for [passengerCount] people. Offline tickets are queued.
  Future<TicketModel> issueTicket({
    required String originStop,
    required String destinationStop,
    required String passengerType,
    required String paymentMethod,
    required int passengerCount,
    required double fareAmount,
  }) async {
    final number = _nextTicketNumber++;
    final routeDigits = _activeShift.routeNumber.split(' ').last;
    final ticket = TicketModel(
      ticketId: 'TCK-$number',
      ticketNumber: 'SR-$routeDigits-$number',
      shiftId: _activeShift.shiftId,
      busId: _activeShift.busId,
      routeNumber: _activeShift.routeNumber,
      conductorId: _activeShift.conductorId,
      originStop: originStop,
      destinationStop: destinationStop,
      passengerType: passengerType,
      paymentMethod: paymentMethod,
      fareAmount: fareAmount,
      passengerCount: passengerCount,
      issuedAt: DateTime.now(),
      isSynced: _isOnline,
    );

    _tickets.insert(0, ticket);
    _activeShift = _activeShift.copyWith(
      currentOccupancy: _activeShift.currentOccupancy + passengerCount,
      boardedCount: _activeShift.boardedCount + passengerCount,
      totalTicketsIssued: _activeShift.totalTicketsIssued + 1,
      totalRevenue: _activeShift.totalRevenue + fareAmount,
    );
    await _changed();
    return ticket;
  }

  /// Counts passengers who boarded without a new ticket (e.g. pass holders).
  Future<void> incrementPassengerCount(int count) {
    _activeShift = _activeShift.copyWith(
      currentOccupancy: _activeShift.currentOccupancy + count,
      boardedCount: _activeShift.boardedCount + count,
    );
    return _changed();
  }

  Future<void> alightPassengers(int count) {
    final leaving = count.clamp(0, _activeShift.currentOccupancy);
    _activeShift = _activeShift.copyWith(
      currentOccupancy: _activeShift.currentOccupancy - leaving,
      exitedCount: _activeShift.exitedCount + leaving,
    );
    return _changed();
  }

  Future<void> setCurrentStopIndex(int index) async {
    if (index < 0 || index >= _activeShift.stops.length) return;
    _activeShift = _activeShift.copyWith(currentStopIndex: index);
    await _changed();
  }

  /// Marks queued tickets as synced and returns how many there were. Does
  /// nothing while offline. There is no server yet, so the delay stands in for
  /// the upload.
  Future<int> syncPendingQueue() async {
    if (!_isOnline) return 0;
    final sending = {for (final t in pendingTickets) t.ticketId};
    await Future.delayed(const Duration(milliseconds: 800));
    if (!_isOnline) return 0;

    for (var i = 0; i < _tickets.length; i++) {
      if (sending.contains(_tickets[i].ticketId)) {
        _tickets[i] = _tickets[i].copyWith(isSynced: true);
      }
    }
    await _changed();
    return sending.length;
  }

  /// Signs a conductor in to [bus], resuming their shift if it is still open.
  Future<void> signIn({
    required String conductorId,
    required BusModel bus,
  }) async {
    if (_activeShift.isActive &&
        _activeShift.busId == bus.busId &&
        _activeShift.conductorId == conductorId) {
      return;
    }
    final now = DateTime.now();
    await startNewShift(BusShiftModel(
      shiftId: 'SHIFT-${now.millisecondsSinceEpoch}',
      busId: bus.busId,
      routeNumber: bus.routeNumber,
      routeName: bus.routeName,
      conductorId: conductorId,
      conductorName:
          conductorId == demoConductorId ? demoConductorName : conductorId,
      totalCapacity: bus.totalCapacity,
      currentOccupancy: 0,
      currentStopIndex: 0,
      stops: bus.stops,
      startTime: now,
    ));
  }

  /// Starts a shift. Synced tickets are dropped; unsynced ones stay queued.
  Future<void> startNewShift(BusShiftModel newShift) {
    _tickets.removeWhere((t) => t.isSynced);
    _activeShift = newShift;
    _publishedCount = newShift.currentOccupancy;
    return _changed();
  }

  Future<void> endShift() {
    _activeShift = _activeShift.copyWith(isActive: false);
    return _changed();
  }
}
