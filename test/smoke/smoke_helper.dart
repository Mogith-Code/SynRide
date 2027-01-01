import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncride/app.dart';

const appRoutes = [
  '/',
  '/passenger/onboarding',
  '/passenger/login',
  '/passenger/register',
  '/passenger/home',
  '/passenger/search',
  '/passenger/map',
  '/passenger/recommendations',
  '/passenger/bus-details',
  '/passenger/occupancy',
  '/passenger/profile',
  '/passenger/notifications',
  '/conductor/login',
  '/conductor/home',
  '/conductor/issue-ticket',
  '/conductor/history',
  '/conductor/sync-queue',
  '/conductor/shift',
  '/conductor/passenger-exit',
  '/conductor/trip-summary',
  '/admin',
];

const _adminTabs = [
  'Dashboard',
  'Live Buses',
  'Analytics',
  'Reports',
  'Routes',
  'Drivers',
  'AI Predictions',
  'Settings',
];

/// Opens every route at [size] and fails on any build or layout error.
void smokeTestRoutes(Size size) {
  for (final route in appRoutes) {
    testWidgets('$route renders without errors', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const SyncRideApp());
      if (route != '/') {
        tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(route);
        // Some screens animate forever, so pumpAndSettle would time out.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final tab in _adminTabs) {
    testWidgets('admin tab "$tab" renders without errors', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const SyncRideApp());
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/admin');
      await tester.pumpAndSettle();
      final menu = find.byTooltip('Open menu');
      if (menu.evaluate().isNotEmpty) {
        await tester.tap(menu);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(ListTile, tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
