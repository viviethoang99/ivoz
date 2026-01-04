import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_post_state.dart';
import '../providers/user_post_provider.dart';
import '../widget/pagination_controls.dart';
import '../widget/post_card.dart';

class UserPostScreen extends ConsumerStatefulWidget {
  final String userUrl;
  final String userName;

  const UserPostScreen({
    super.key,
    required this.userUrl,
    required this.userName,
  });

  @override
  ConsumerState<UserPostScreen> createState() => _UserPostScreenState();
}

class _UserPostScreenState extends ConsumerState<UserPostScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(userPostProvider(widget.userUrl));
    final notifier = ref.read(userPostProvider(widget.userUrl).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.userName}\'s Posts'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(
              postState.showMemberSignature
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            onPressed: () => notifier.toggleSignature(),
            tooltip: 'Toggle Signatures',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          if (postState.isLoading && postState.downloadProgress < 1.0)
            LinearProgressIndicator(value: postState.downloadProgress),

          // Pagination info
          if (postState.totalPage > 1)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: Colors.grey.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Page ${postState.currentPage} of ${postState.totalPage}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${postState.posts.length} posts',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

          // Posts list
          Expanded(child: _buildContent(postState, notifier)),

          // Bottom pagination
          if (postState.totalPage > 1 && !postState.isLoading)
            PaginationControls(
              currentPage: postState.currentPage,
              totalPage: postState.totalPage,
              onPrevious: postState.currentPage > 1
                  ? () => notifier.loadPreviousPage()
                  : null,
              onNext: postState.currentPage < postState.totalPage
                  ? () => notifier.loadNextPage()
                  : null,
              onGoToPage: (page) => notifier.goToPage(page),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(UserPostState state, UserPostNotifier notifier) {
    if (state.isLoading && state.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.posts.isEmpty) {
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
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.posts.isEmpty) {
      return const Center(child: Text('No posts found'));
    }

    return RefreshIndicator(
      onRefresh: () => notifier.refresh(),
      child: ListView.builder(
        controller: _scrollController,
        itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.posts.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final post = state.posts[index];
          return PostCard(
            post: post,
            onQuote: () {
              // Implement quote
            },
            onReply: () {
              // Implement reply
            },
          );
        },
      ),
    );
  }
}
