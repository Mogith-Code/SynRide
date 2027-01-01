import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncride/core/data/demo_fleet.dart';
import 'package:syncride/features/conductor/data/models/ticket_model.dart';
import 'package:syncride/features/conductor/data/repositories/ticket_repository.dart';
import 'package:syncride/features/passenger/data/repositories/passenger_repository.dart';

Future<TicketModel> issue(TicketRepository repo, {int passengers = 1}) =>
    repo.issueTicket(
      originStop: repo.activeShift.currentStop,
      destinationStop: repo.activeShift.nextStop,
      passengerType: 'Adult',
      paymentMethod: 'Cash',
      passengerCount: passengers,
      fareAmount: 25.0 * passengers,
    );

void main() {
  late TicketRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = TicketRepository();
  });

  test('demo shift totals match its tickets', () {
    final shift = repo.activeShift;
    expect(shift.totalTicketsIssued, repo.tickets.length);
    expect(shift.totalRevenue,
        repo.tickets.fold<double>(0, (sum, t) => sum + t.fareAmount));
    expect(shift.boardedCount - shift.exitedCount, shift.currentOccupancy);
  });

  test('issuing a ticket updates occupancy, revenue and the ticket count',
      () async {
    final before = repo.activeShift;
    final ticket = await issue(repo, passengers: 2);

    expect(repo.activeShift.currentOccupancy, before.currentOccupancy + 2);
    expect(repo.activeShift.totalRevenue, before.totalRevenue + 50);
    expect(repo.activeShift.totalTicketsIssued, before.totalTicketsIssued + 1);
    expect(repo.tickets.first.ticketId, ticket.ticketId);
    expect(ticket.isSynced, isTrue);
  });

  test('offline tickets stay queued until the conductor is back online',
      () async {
    await repo.setOnlineStatus(false);
    await issue(repo);
    expect(repo.pendingTickets, hasLength(1));

    expect(await repo.syncPendingQueue(), 0);
    expect(repo.pendingTickets, hasLength(1));

    await repo.setOnlineStatus(true);
    expect(await repo.syncPendingQueue(), 1);
    expect(repo.pendingTickets, isEmpty);
  });

  test('passengers see the last synced count while the conductor is offline',
      () async {
    final passengers = PassengerRepository(tickets: repo);
    int onBoard() => passengers.getBusById('Bus 177').currentOccupancy;

    expect(onBoard(), 18);
    await issue(repo);
    expect(onBoard(), 19);

    await repo.setOnlineStatus(false);
    await issue(repo);
    expect(onBoard(), 19);

    await repo.setOnlineStatus(true);
    expect(onBoard(), 20);
  });

  test('tickets and shift survive an app restart', () async {
    await repo.setOnlineStatus(false);
    final ticket = await issue(repo);

    final restarted = TicketRepository();
    await restarted.load();

    expect(restarted.isOnline, isFalse);
    expect(restarted.pendingTickets.single.ticketNumber, ticket.ticketNumber);
    expect(restarted.activeShift.currentOccupancy, 19);
    expect((await issue(restarted)).ticketNumber, isNot(ticket.ticketNumber));
  });

  test('an unreadable save falls back to the demo shift and is kept', () async {
    SharedPreferences.setMockInitialValues({'conductor_state_v1': '{broken'});
    await repo.load();
    final prefs = await SharedPreferences.getInstance();

    expect(repo.activeShift.busId, 'Bus 177');
    expect(prefs.getString('conductor_state_v1_unreadable'), '{broken');
  });

  test('signing in to another bus starts fresh but keeps unsynced tickets',
      () async {
    await repo.setOnlineStatus(false);
    await issue(repo);
    await repo.signIn(conductorId: 'CND-1', bus: demoFleet[1]);

    expect(repo.activeShift.busId, 'Bus 203');
    expect(repo.activeShift.currentOccupancy, 0);
    expect(repo.tickets, isEmpty);
    expect(repo.pendingTickets, hasLength(1));
  });

  test('signing in again resumes the open shift', () async {
    final shiftId = repo.activeShift.shiftId;
    await repo.signIn(
        conductorId: TicketRepository.demoConductorId, bus: demoFleet.first);
    expect(repo.activeShift.shiftId, shiftId);
  });

  test('more passengers cannot leave than are on board', () async {
    await repo.alightPassengers(500);
    expect(repo.activeShift.currentOccupancy, 0);
    expect(repo.activeShift.exitedCount, repo.activeShift.boardedCount);
  });
}
