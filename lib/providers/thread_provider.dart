import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:ivoz/providers/dio_provider.dart';
import '../services/thread_list_parser_service.dart';
import '../models/thread_list_state.dart';
import '../models/thread_model.dart';

final threadListParserServiceProvider = Provider<ThreadListParserService>((
  ref,
) {
  final dioClient = ref.watch(dioClientProvider);
  return ThreadListParserService(dioClient);
});

final threadListProvider =
    StateNotifierProvider.family<ThreadListNotifier, ThreadListState, String>(
      (ref, forumPath) => ThreadListNotifier(ref, forumPath),
    );

class ThreadListNotifier extends StateNotifier<ThreadListState> {
  final Ref ref;
  final String forumPath;
  int retryCount = 0;
  static const maxRetries = 3;

  ThreadListNotifier(this.ref, this.forumPath)
    : super(const ThreadListState()) {
    loadThreads();
  }

  Future<void> loadThreads({int? page}) async {
    final targetPage = page ?? state.currentPage;

    state = state.copyWith(
      isLoading: targetPage == 1,
      isLoadingMore: targetPage > 1,
      errorMessage: null,
    );

    try {
      final service = ref.read(threadListParserServiceProvider);

      final threadListData = await service.fetchThreadList(
        forumPath: forumPath,
        page: targetPage,
        onProgress: (progress) {},
      );

      state = state.copyWith(
        threads: threadListData.threads,
        currentPage: threadListData.currentPage,
        totalPage: threadListData.totalPage,
        ableToPost: threadListData.ableToPost,
        prefixList: threadListData.prefixList,
        forumUrl: threadListData.forumUrl,
        csrfToken: threadListData.csrfToken,
        userNotification: threadListData.userNotification,
        isLoading: false,
        isLoadingMore: false,
      );

      retryCount = 0;
    } catch (e) {
      if (retryCount < maxRetries) {
        retryCount++;
        log('Retry attempt $retryCount/$maxRetries');
        await Future.delayed(Duration(seconds: retryCount));
        return loadThreads(page: page);
      }

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.currentPage < state.totalPage && !state.isLoadingMore) {
      await loadThreads(page: state.currentPage + 1);
    }
  }

  Future<void> loadPreviousPage() async {
    if (state.currentPage > 1 && !state.isLoadingMore) {
      await loadThreads(page: state.currentPage - 1);
    }
  }

  Future<void> goToPage(int page) async {
    if (page >= 1 && page <= state.totalPage && page != state.currentPage) {
      await loadThreads(page: page);
    }
  }

  Future<void> refresh() async {
    retryCount = 0;
    await loadThreads(page: state.currentPage);
  }

  void cancelLoading() {
    state = state.copyWith(isLoading: false, isLoadingMore: false);
  }
}

final currentPageThreadsProvider = Provider.family<List<ThreadModel>, String>((
  ref,
  forumPath,
) {
  final threadListState = ref.watch(threadListProvider(forumPath));
  return threadListState.threads;
});

final paginationInfoProvider = Provider.family<Map<String, int>, String>((
  ref,
  forumPath,
) {
  final threadListState = ref.watch(threadListProvider(forumPath));
  return {
    'currentPage': threadListState.currentPage,
    'totalPage': threadListState.totalPage,
  };
});

final canPostProvider = Provider.family<bool, String>((ref, forumPath) {
  final threadListState = ref.watch(threadListProvider(forumPath));
  return threadListState.ableToPost;
});
