import 'package:flutter/material.dart';
import 'app.dart';
import 'features/conductor/data/repositories/ticket_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TicketRepository.instance.load();
  runApp(const SyncRideApp());
}
