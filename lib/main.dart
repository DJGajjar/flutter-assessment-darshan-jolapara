import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/injection.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation for the video feed
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive for local storage
  await Hive.initFlutter();
  await _registerHiveAdapters();

  // Setup Dependency Injection
  await configureDependencies();

  runApp(const ReelFlowApp());
}

Future<void> _registerHiveAdapters() async {
  // Open boxes
  await Hive.openBox('settings');
  await Hive.openBox('bookmarks');
  await Hive.openBox('downloads');
  await Hive.openBox('explore_filters');
}
