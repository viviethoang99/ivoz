import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/post_detail_model.dart';
import '../services/user_post_parser_service.dart';
import '../models/user_post_state.dart';
import 'dio_provider.dart';

// Service provider
final userPostParserServiceProvider = Provider<UserPostParserService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return UserPostParserService(dioClient);
});

// User Post State Notifier
final userPostProvider =
    StateNotifierProvider.family<UserPostNotifier, UserPostState, String>(
      (ref, url) => UserPostNotifier(ref, url),
    );

class UserPostNotifier extends StateNotifier<UserPostState> {
  final Ref ref;
  final String baseUrl;
  int retryCount = 0;
  static const maxRetries = 3;

  UserPostNotifier(this.ref, this.baseUrl) : super(const UserPostState()) {
    loadPosts();
  }

  /// Load posts for current page
  Future<void> loadPosts({int? page, bool append = false}) async {
    final targetPage = page ?? state.currentPage;

    state = state.copyWith(
      isLoading: !append,
      isLoadingMore: append,
      errorMessage: null,
    );

    try {
      final service = ref.read(userPostParserServiceProvider);

      final userPostData = await service.fetchUserPosts(
        url: targetPage > 1 ? '$baseUrl/page-$targetPage' : baseUrl,
        showSignature: state.showMemberSignature,
        onProgress: (progress) {
          state = state.copyWith(downloadProgress: progress);
        },
      );

      List<PostDetailModel> allPosts;
      if (append) {
        // Append new posts to existing ones
        allPosts = [...state.posts, ...userPostData.posts];
      } else {
        // Replace posts
        allPosts = userPostData.posts;
      }

      state = state.copyWith(
        posts: allPosts,
        currentPage: userPostData.currentPage,
        totalPage: userPostData.totalPage,
        fullUrl: userPostData.fullUrl,
        csrfToken: userPostData.csrfToken,
        userNotification: userPostData.userNotification,
        isLoading: false,
        isLoadingMore: false,
        downloadProgress: 1.0,
      );

      retryCount = 0;
    } catch (e) {
      if (retryCount < maxRetries) {
        retryCount++;
        print('Retry attempt $retryCount/$maxRetries');
        await Future.delayed(Duration(seconds: retryCount));
        return loadPosts(page: page, append: append);
      }

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Load next page
  Future<void> loadNextPage() async {
    if (state.currentPage < state.totalPage && !state.isLoadingMore) {
      await loadPosts(page: state.currentPage + 1, append: false);
    }
  }

  /// Load previous page
  Future<void> loadPreviousPage() async {
    if (state.currentPage > 1 && !state.isLoadingMore) {
      await loadPosts(page: state.currentPage - 1, append: false);
    }
  }

  /// Go to specific page
  Future<void> goToPage(int page) async {
    if (page >= 1 && page <= state.totalPage && page != state.currentPage) {
      await loadPosts(page: page, append: false);
    }
  }

  /// Refresh current page
  Future<void> refresh() async {
    retryCount = 0;
    await loadPosts(page: state.currentPage, append: false);
  }

  /// Toggle signature display
  void toggleSignature() {
    state = state.copyWith(showMemberSignature: !state.showMemberSignature);
    refresh();
  }

  /// Clear cache and reload
  void clearAndReload() {
    state = const UserPostState();
    loadPosts();
  }
}

// Derived providers
final userPostsProvider = Provider.family<List<PostDetailModel>, String>((ref, url) {
  final postState = ref.watch(userPostProvider(url));
  return postState.posts;
});

final userPostPaginationProvider = Provider.family<Map<String, int>, String>((
  ref,
  url,
) {
  final postState = ref.watch(userPostProvider(url));
  return {
    'currentPage': postState.currentPage,
    'totalPage': postState.totalPage,
  };
});
