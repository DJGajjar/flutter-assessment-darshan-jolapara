import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';

import '../network/dio_client.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);

  final dio = DioClient.create();
  getIt.registerSingleton<Dio>(dio);

  final bookmarksBox = Hive.box('bookmarks');
  final settingsBox = Hive.box('settings');
  final downloadsBox = Hive.box('downloads');
}
