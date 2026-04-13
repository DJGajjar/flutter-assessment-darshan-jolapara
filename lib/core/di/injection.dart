import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';

import '../network/dio_client.dart';
import '../../features/video_feed/data/datasources/video_feed_remote_datasource.dart';
import '../../features/video_feed/data/repositories/video_feed_repository_impl.dart';
import '../../features/video_feed/domain/repositories/video_feed_repository.dart';
import '../../features/video_feed/domain/usecases/get_video_feed_usecase.dart';
import '../../features/video_feed/presentation/bloc/video_feed_bloc.dart';
import '../../features/hls_player/presentation/bloc/hls_player_bloc.dart';
import '../../features/image_gallery/data/datasources/image_remote_datasource.dart';
import '../../features/image_gallery/data/repositories/image_repository_impl.dart';
import '../../features/image_gallery/domain/repositories/image_repository.dart';
import '../../features/image_gallery/domain/usecases/get_images_usecase.dart';
import '../../features/image_gallery/presentation/bloc/image_gallery_bloc.dart';
import '../../features/explore/presentation/bloc/explore_bloc.dart';
import '../../features/bookmarks/data/datasources/bookmarks_local_datasource.dart';
import '../../features/bookmarks/data/repositories/bookmarks_repository_impl.dart';
import '../../features/bookmarks/domain/repositories/bookmarks_repository.dart';
import '../../features/bookmarks/domain/usecases/toggle_bookmark_usecase.dart';
import '../../features/bookmarks/domain/usecases/get_bookmarks_usecase.dart';
import '../../features/bookmarks/presentation/bloc/bookmarks_bloc.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_settings_usecase.dart';
import '../../features/settings/domain/usecases/save_settings_usecase.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';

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

  // --- Video Feed ---
  getIt.registerLazySingleton<VideoFeedRemoteDataSource>(
      () => VideoFeedRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<VideoFeedRepository>(
      () => VideoFeedRepositoryImpl(getIt<VideoFeedRemoteDataSource>()));
  getIt.registerLazySingleton(
      () => GetVideoFeedUseCase(getIt<VideoFeedRepository>()));
  getIt.registerFactory(() => VideoFeedBloc(getIt<GetVideoFeedUseCase>()));

  // --- HLS Player ---
  getIt.registerFactory(() => HlsPlayerBloc());

  // --- Image Gallery ---
  getIt.registerLazySingleton<ImageRemoteDataSource>(
      () => ImageRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<ImageRepository>(
      () => ImageRepositoryImpl(getIt<ImageRemoteDataSource>()));
  getIt.registerLazySingleton(() => GetImagesUseCase(getIt<ImageRepository>()));
  getIt.registerFactory(() => ImageGalleryBloc(getIt<GetImagesUseCase>()));

  // --- Explore ---
  getIt.registerFactory(() => ExploreBloc(
        getIt<GetVideoFeedUseCase>(),
        getIt<GetImagesUseCase>(),
        Hive.box('explore_filters'),
      ));

  // --- Bookmarks ---
  getIt.registerLazySingleton<BookmarksLocalDataSource>(
      () => BookmarksLocalDataSourceImpl(bookmarksBox, downloadsBox));
  getIt.registerLazySingleton<BookmarksRepository>(
      () => BookmarksRepositoryImpl(getIt<BookmarksLocalDataSource>()));
  getIt.registerLazySingleton(
      () => ToggleBookmarkUseCase(getIt<BookmarksRepository>()));
  getIt.registerLazySingleton(
      () => GetBookmarksUseCase(getIt<BookmarksRepository>()));
  getIt.registerFactory(() => BookmarksBloc(
        getIt<GetBookmarksUseCase>(),
        getIt<ToggleBookmarkUseCase>(),
      ));

  // --- Settings ---
  getIt.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(settingsBox));
  getIt.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<SettingsLocalDataSource>()));
  getIt.registerLazySingleton(
      () => GetSettingsUseCase(getIt<SettingsRepository>()));
  getIt.registerLazySingleton(
      () => SaveSettingsUseCase(getIt<SettingsRepository>()));
  getIt.registerFactory(() => SettingsBloc(
        getIt<GetSettingsUseCase>(),
        getIt<SaveSettingsUseCase>(),
      ));
}
