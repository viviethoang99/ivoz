import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/thread_list_state.dart';
import '../providers/thread_provider.dart';
import '../widget/pagination_controls.dart';
import '../widget/thread_card.dart';

class ThreadListScreenNew extends ConsumerStatefulWidget {
  final String forumPath;
  final String forumTitle;

  const ThreadListScreenNew({
    super.key,
    required this.forumPath,
    required this.forumTitle,
  });

  @override
  ConsumerState<ThreadListScreenNew> createState() =>
      _ThreadListScreenNewState();
}

class _ThreadListScreenNewState extends ConsumerState<ThreadListScreenNew> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final threadListState = ref.watch(threadListProvider(widget.forumPath));
    final notifier = ref.read(threadListProvider(widget.forumPath).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.forumTitle),
        backgroundColor: Colors.transparent,
        actions: [
          // Post button (if able to post)
          if (threadListState.ableToPost)
            IconButton(
              icon: const Icon(Icons.create),
              onPressed: () {
                // Navigate to create thread screen
                _showCreateThreadDialog();
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Pagination info
          if (threadListState.totalPage > 1)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: Colors.grey.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Page ${threadListState.currentPage} of ${threadListState.totalPage}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // Thread list
          Expanded(child: _buildThreadList(threadListState, notifier)),

          // Bottom pagination controls
          if (threadListState.totalPage > 1 && !threadListState.isLoading)
            PaginationControls(
              currentPage: threadListState.currentPage,
              totalPage: threadListState.totalPage,
              onPrevious: () => notifier.loadPreviousPage(),
              onNext: () => notifier.loadNextPage(),
              onGoToPage: (page) => notifier.goToPage(page),
            ),
        ],
      ),
      floatingActionButton: threadListState.ableToPost
          ? FloatingActionButton(
              onPressed: _showCreateThreadDialog,
              child: const Icon(Icons.create),
            )
          : null,
    );
  }

  Widget _buildThreadList(ThreadListState state, ThreadListNotifier notifier) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.threads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(state.errorMessage!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => notifier.refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (state.threads.isEmpty) {
      return const Center(child: Text('Không có thread nào'));
    }

    return RefreshIndicator(
      onRefresh: () => notifier.refresh(),
      child: ListView.builder(
        controller: _scrollController,
        itemCount: state.threads.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.threads.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final thread = state.threads[index];
          return ThreadCard(
            thread: thread,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/thread',
                arguments: {'url': thread.link, 'title': thread.title},
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateThreadDialog() {
    final state = ref.read(threadListProvider(widget.forumPath));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Thread'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.prefixList.isNotEmpty) ...[
              const Text('Available Prefixes:'),
              const SizedBox(height: 8),
              ...state.prefixList.map((prefix) => Text('• ${prefix.text}')),
            ] else
              const Text('Create new thread feature coming soon! '),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
