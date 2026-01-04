import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html_video/flutter_html_video.dart';
import '../models/post_detail_model.dart';
import 'package:intl/intl.dart';

class PostCard extends StatelessWidget {
  final PostDetailModel post;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onQuote;
  final VoidCallback? onReply;

  const PostCard({
    super.key,
    required this.post,
    this.onEdit,
    this.onDelete,
    this.onQuote,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with author info
          _buildHeader(context),

          const Divider(height: 1),

          // Post content
          _buildContent(context),

          // Footer with actions
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue.shade100,
            backgroundImage: post.avatarUrl != null
                ? CachedNetworkImageProvider(post.avatarUrl!)
                : null,
            child: post.avatarUrl == null
                ? Text(
                    post.author[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 12),

          // Author info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      post.author,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // if (post.userPostCount != null)
                    //   Container(
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 6,
                    //       vertical: 2,
                    //     ),
                    //     decoration: BoxDecoration(
                    //       color: Colors.blue.shade100,
                    //       borderRadius: BorderRadius.circular(10),
                    //     ),
                    //     child: Text(
                    //       '${post.userPostCount} posts',
                    //       style: TextStyle(
                    //         fontSize: 10,
                    //         color: Colors.blue.shade700,
                    //       ),
                    //     ),
                    //   ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(post.postTime),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '#${post.postNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // More options
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit?.call();
                  break;
                case 'delete':
                  onDelete?.call();
                  break;
                case 'quote':
                  onQuote?.call();
                  break;
                case 'reply':
                  onReply?.call();
                  break;
                case 'report':
                  _showReportDialog(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              if (onEdit != null)
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
              if (onDelete != null)
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              if (onQuote != null)
                const PopupMenuItem(
                  value: 'quote',
                  child: Row(
                    children: [
                      Icon(Icons.format_quote, size: 18),
                      SizedBox(width: 8),
                      Text('Quote'),
                    ],
                  ),
                ),
              if (onReply != null)
                const PopupMenuItem(
                  value: 'reply',
                  child: Row(
                    children: [
                      Icon(Icons.reply, size: 18),
                      SizedBox(width: 8),
                      Text('Reply'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag, size: 18),
                    SizedBox(width: 8),
                    Text('Report'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Normalize HTML to ensure lazy-loaded images display
          Html(
            data: _normalizeHtml(post.content),
            style: {
              "body": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
                fontSize: FontSize(15),
                lineHeight: const LineHeight(1.5),
              ),
              "blockquote": Style(
                backgroundColor: Colors.grey.shade100,
                padding: HtmlPaddings.all(12),
                margin: Margins.symmetric(vertical: 8),
                border: Border(left: BorderSide(color: Colors.blue, width: 4)),
              ),
              // Avoid forcing image width; let it size naturally
              "img": Style(),
              "a": Style(
                color: Colors.blue,
                textDecoration: TextDecoration.none,
              ),
            },
            extensions: [
              OnImageTapExtension(
                onImageTap: (src, imgAttributes, element) async {
                  // // Handle an image being tapped
                  // await _handleURL(src, context);
                },
              ),
              VideoHtmlExtension(),
            ],
            onLinkTap: (url, attributes, element) {
              if (url != null) {
                // Handle link tap
                _handleLinkTap(context, url);
              }
            },
          ),

          // Signature
          if (post.signature != null && post.signature!.isNotEmpty) ...[
            const Divider(height: 24),
            Html(
              data: post.signature!,
              style: {
                "body": Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  fontSize: FontSize(12),
                  color: Colors.grey.shade600,
                ),
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          // Like button
          // TextButton.icon(
          //   onPressed: () {
          //     // Implement like functionality
          //     ScaffoldMessenger.of(context).showSnackBar(
          //       const SnackBar(content: Text('Like feature coming soon!')),
          //     );
          //   },
          //   icon: Icon(
          //     post.likeCount > 0 ? Icons.favorite : Icons.favorite_border,
          //     size: 18,
          //     color: post.likeCount > 0 ? Colors.red : Colors.grey,
          //   ),
          //   label: Text(
          //     post.likeCount > 0 ? '${post.likeCount}' : 'Like',
          //     style: TextStyle(
          //       fontSize: 13,
          //       color: post.likeCount > 0 ? Colors.red : Colors.grey.shade700,
          //     ),
          //   ),
          //   style: TextButton.styleFrom(
          //     padding: const EdgeInsets.symmetric(horizontal: 8),
          //     minimumSize: const Size(0, 32),
          //   ),
          // ),
          const SizedBox(width: 8),

          // Reply button
          if (onReply != null)
            TextButton.icon(
              onPressed: onReply,
              icon: const Icon(Icons.reply, size: 18),
              label: const Text('Reply', style: TextStyle(fontSize: 13)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
            ),

          const Spacer(),

          // Share button
          IconButton(
            onPressed: () {
              // Implement share
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Share post #${post.postNumber}')),
              );
            },
            icon: const Icon(Icons.share, size: 18),
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return DateFormat('MMM d, y').format(date);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Post'),
        content: const Text(
          'Report this post for violating community guidelines?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Post reported')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  void _handleLinkTap(BuildContext context, String url) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Link:  $url')));
  }

  String _normalizeHtml(String html) {
    String normalized = html.replaceAll(
      RegExp(r"<noscript[\s\S]*?<\/noscript>"),
      "",
    );

    normalized = normalized.replaceAllMapped(RegExp(r"<img[^>]*>"), (match) {
      final tag = match.group(0)!;

      final dataUrl = RegExp(r'\bdata-url="([^"]+)"').firstMatch(tag)?.group(1);
      final dataSrc = RegExp(r'\bdata-src="([^"]+)"').firstMatch(tag)?.group(1);
      final currentSrcMatch = RegExp(r'\bsrc="([^"]*)"').firstMatch(tag);
      final currentSrc = currentSrcMatch?.group(1);

      String chosen = dataUrl ?? dataSrc ?? currentSrc ?? "";

      if (chosen.isEmpty) return tag;

      String updated = tag;

      if (currentSrcMatch != null) {
        updated = updated.replaceRange(
          currentSrcMatch.start,
          currentSrcMatch.end,
          'src="$chosen"',
        );
      } else {
        updated = updated.replaceFirst(RegExp(r"<img"), '<img src="$chosen"');
      }

      updated = updated.replaceAllMapped(
        RegExp(r'\bclass="([^"]*)lazyload([^"]*)"'),
        (m) {
          final fullAttr = m.group(0)!;
          final value =
              RegExp(r'"([^"]*)"').firstMatch(fullAttr)?.group(1) ?? '';
          final cleaned = value
              .replaceAll('lazyload', '')
              .trim()
              .replaceAll(RegExp(r'\s+'), ' ');
          return 'class="$cleaned"';
        },
      );

      updated = updated.replaceAll(RegExp(r'\swidth="[^\"]*"'), '');
      updated = updated.replaceAll(RegExp(r'\sheight="[^\"]*"'), '');

      return updated;
    });

    return normalized;
  }
}
