import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../services/home_parser_service.dart';
import '../models/home_category_model.dart';
import '../models/user_notification_model.dart';
import 'dio_provider.dart';

// Service provider
final homeParserServiceProvider = Provider<HomeParserService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return HomeParserService(dioClient);
});

// Download progress provider
final downloadProgressProvider = StateProvider<double>((ref) => 0.0);

// Home page state provider
final homePageProvider = StateNotifierProvider<HomePageNotifier, HomePageState>(
  (ref) => HomePageNotifier(ref),
);

// State classes
class HomePageState {
  final List<HomeCategoryModel> categories;
  final UserNotificationModel? userNotification;
  final bool isLoading;
  final String? errorMessage;
  final double downloadProgress;

  HomePageState({
    this.categories = const [],
    this.userNotification,
    this.isLoading = false,
    this.errorMessage,
    this.downloadProgress = 0.0,
  });

  HomePageState copyWith({
    List<HomeCategoryModel>? categories,
    UserNotificationModel? userNotification,
    bool? isLoading,
    String? errorMessage,
    double? downloadProgress,
  }) {
    return HomePageState(
      categories: categories ?? this.categories,
      userNotification: userNotification ?? this.userNotification,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }
}

// State Notifier
class HomePageNotifier extends StateNotifier<HomePageState> {
  final Ref ref;
  int retryCount = 0;
  static const maxRetries = 3;

  HomePageNotifier(this.ref) : super(HomePageState()) {
    loadHomePage();
  }

  Future<void> loadHomePage() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final service = ref.read(homeParserServiceProvider);

      final homePageData = await service.fetchHomePage(
        onProgress: (progress) {
          state = state.copyWith(downloadProgress: progress);
        },
      );

      // Save to cache
      await _saveToCache(homePageData);

      state = state.copyWith(
        categories: homePageData.categories,
        userNotification: homePageData.userNotification,
        isLoading: false,
        downloadProgress: 1.0,
      );

      retryCount = 0;
    } catch (e) {
      if (retryCount < maxRetries) {
        retryCount++;
        log('Retry attempt $retryCount/$maxRetries');
        await Future.delayed(Duration(seconds: retryCount));
        return loadHomePage();
      }

      state = state.copyWith(isLoading: false, errorMessage: e.toString());

      // Load from cache on error
      await _loadFromCache();
    }
  }

  Future<void> refresh() async {
    retryCount = 0;
    await loadHomePage();
  }

  Future<void> _saveToCache(HomePageData data) async {
    try {
      // Implement cache logic (SharedPreferences, Hive, etc.)
      // Example with get_storage:
      // final storage = GetStorage();
      // await storage. write('homeCategories', data.categories.map((e) => e.toJson()).toList());
      // await storage.write('userNotification', data.userNotification.toJson());
    } catch (e) {
      log('Error saving to cache: $e');
    }
  }

  Future<void> _loadFromCache() async {
    try {
      // Implement cache loading
      // final storage = GetStorage();
      // final cachedCategories = storage.read('homeCategories');
      // if (cachedCategories != null) {
      //   final categories = (cachedCategories as List)
      //       .map((e) => HomeCategoryModel.fromJson(e))
      //       .toList();
      //   state = state.copyWith(categories: categories);
      // }
    } catch (e) {
      log('Error loading from cache:  $e');
    }
  }
}

// Individual providers for specific data
final userNotificationProvider = Provider<UserNotificationModel?>((ref) {
  final homeState = ref.watch(homePageProvider);
  return homeState.userNotification;
});

final categoriesProvider = Provider<List<HomeCategoryModel>>((ref) {
  final homeState = ref.watch(homePageProvider);
  return homeState.categories;
});

final isLoadingProvider = Provider<bool>((ref) {
  final homeState = ref.watch(homePageProvider);
  return homeState.isLoading;
});
