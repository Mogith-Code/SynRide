import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncride/app.dart';
import 'package:syncride/features/conductor/data/repositories/ticket_repository.dart';

Future<void> open(WidgetTester tester, [String? route, Object? args]) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SyncRideApp());
  if (route != null) {
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(route, arguments: args);
    await tester.pumpAndSettle();
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => TicketRepository.instance = TicketRepository());

  testWidgets('the hub opens all three apps', (tester) async {
    await open(tester);
    expect(find.text('Launch Passenger App'), findsOneWidget);
    expect(find.text('Open Conductor Portal'), findsOneWidget);
    expect(find.text('Open Admin Web Portal'), findsOneWidget);
  });

  testWidgets('a ticket issued by the conductor reaches every screen',
      (tester) async {
    await open(tester, '/conductor/login');
    await tapText(tester, 'Sign In as Conductor');
    expect(find.text('Conductor Dashboard'), findsOneWidget);
    expect(find.text('Medium 45%'), findsOneWidget);

    await tapText(tester, 'Issue Ticket');
    await tapText(tester, 'Adult');
    await tapText(tester, 'Issue Adult Ticket');
    await tapText(tester, 'Done');
    expect(find.text('19'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Medium 48%'), findsOneWidget);

    await tapText(tester, 'Trip History');
    expect(find.text('SR-177-1012'), findsOneWidget);

    await open(tester, '/passenger/occupancy', 'Bus 177');
    expect(find.text('19/40 passengers'), findsOneWidget);
  });

  testWidgets('tapping a bus in search opens that bus', (tester) async {
    await open(tester, '/passenger/search');
    await tester.enterText(find.byType(TextField), 'beach');
    await tester.pumpAndSettle();
    expect(find.text('1 bus found'), findsOneWidget);

    await tapText(tester, 'Bus 215');
    expect(find.text('Ravi Kumar'), findsOneWidget);
    // The map animates for as long as it is open, so it never settles.
    await tester.ensureVisible(find.text('Track Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Track Live'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
        find.textContaining('15 min away', findRichText: true), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Occupancy'));
    await tester.pumpAndSettle();
    expect(find.text('17/49 passengers'), findsOneWidget);
  });

  testWidgets('search filters narrow the list', (tester) async {
    await open(tester, '/passenger/search');
    await tapText(tester, 'Express');
    expect(find.text('2 buses found'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No buses match your search'), findsOneWidget);
  });

  testWidgets('passenger sign-in checks the form', (tester) async {
    await open(tester, '/passenger/login');
    await tapText(tester, 'Sign In');
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'demo@example.com');
    await tester.enterText(find.byType(TextField).last, 'secret1');
    await tapText(tester, 'Sign In');
    expect(find.text('Nearby Buses'), findsOneWidget);
  });

  testWidgets('arriving at stops advances the trip until the last stop',
      (tester) async {
    await open(tester, '/conductor/trip-summary');
    for (final stop in ['University', 'Mall Junction', 'Airport']) {
      await tapText(tester, 'Arrived at $stop');
    }
    expect(find.textContaining('Arrived at'), findsNothing);
    expect(TicketRepository.instance.activeShift.progressPercent, 100);

    await tapText(tester, 'End Trip');
    await tapText(tester, 'End Trip & Logout');
    expect(TicketRepository.instance.activeShift.isActive, isFalse);
    expect(find.text('Conductor Portal'), findsWidgets);
  });
}
