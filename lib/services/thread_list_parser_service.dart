import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import 'package:dio/dio.dart';
import '../models/thread_model.dart';
import '../models/thread_list_state.dart';
import '../models/user_notification_model.dart';
import '../network/dio_client.dart';
import 'package:ivoz/env/env.dart';

class ThreadListParserService {
  final DioClient _dioClient;

  ThreadListParserService(this._dioClient);

  /// Fetch thread list từ forum
  Future<ThreadListData> fetchThreadList({
    required String forumPath,
    int page = 1,
    Function(double)? onProgress,
  }) async {
    try {
      // Normalize to avoid double slashes when appending page segment
      final normalizedForumPath = forumPath.replaceAll(RegExp(r'/+$'), '');
      final url = page > 1
          ? '$normalizedForumPath/page-$page'
          : normalizedForumPath;

      final response = await _dioClient.dio.get(
        url,
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            onProgress(received / total);
          }
        },
      );

      if (response.statusCode == 200) {
        final document = html_parser.parse(response.data);
        return _parseThreadList(document);
      }

      throw Exception('Failed to load threads:  ${response.statusCode}');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout.  Please try again.');
      }
      throw Exception('Error fetching threads: ${e.message}');
    }
  }

  /// Parse thread list document
  ThreadListData _parseThreadList(Document document) {
    // Parse user notification & CSRF token
    final htmlElement = document.getElementsByTagName('html').first;
    final csrfToken = htmlElement.attributes['data-csrf'];
    final isLoggedIn = htmlElement.attributes['data-logged-in'] == 'true';

    int alertCount = 0;
    int conversationCount = 0;

    if (isLoggedIn) {
      try {
        final alertElement = document
            .getElementsByClassName('p-navgroup-link--alerts')
            .first;
        final conversationElement = document
            .getElementsByClassName('p-navgroup-link--conversations')
            .first;

        alertCount =
            int.tryParse(alertElement.attributes['data-badge'] ?? '0') ?? 0;
        conversationCount =
            int.tryParse(conversationElement.attributes['data-badge'] ?? '0') ??
            0;
      } catch (e) {
        print('Error parsing notifications: $e');
      }
    }

    final userNotification = UserNotificationModel(
      alertCount: alertCount,
      conversationCount: conversationCount,
      isLoggedIn: isLoggedIn,
      csrfToken: csrfToken,
    );

    // Parse forum URL
    String? forumUrl;
    try {
      final metaOgUrl = document
          .getElementsByTagName('head')
          .first
          .getElementsByTagName('meta')
          .firstWhere((element) => element.attributes['property'] == 'og:url');

      forumUrl = metaOgUrl.attributes['content'];

      // Remove page parameter
      if (forumUrl != null && forumUrl.contains('page-')) {
        forumUrl = forumUrl.split('page-').first;
      }
    } catch (e) {
      print('Error parsing forum URL: $e');
    }

    // Parse prefix list
    final prefixList = <PrefixModel>[];
    try {
      final prefixSelectElements = document.getElementsByClassName(
        'js-prefixSelect u-noJsOnly input',
      );

      if (prefixSelectElements.isNotEmpty) {
        final optionElements = prefixSelectElements.first.getElementsByTagName(
          'option',
        );

        for (var option in optionElements) {
          prefixList.add(
            PrefixModel(
              value: option.attributes['value'] ?? '',
              text: option.text.trim(),
            ),
          );
        }
      }
    } catch (e) {
      print('Error parsing prefix list: $e');
    }

    // Check if able to post
    bool ableToPost = false;
    try {
      ableToPost = document
          .getElementsByClassName(
            'button--cta button button--icon button--icon--write',
          )
          .isNotEmpty;
    } catch (e) {
      print('Error checking post ability: $e');
    }

    // Parse pagination
    int currentPage = 1;
    int totalPage = 1;

    try {
      final bodyContent = document.getElementsByClassName('p-body-content');

      if (bodyContent.isNotEmpty) {
        final pageNavElements = bodyContent.first.getElementsByClassName(
          'pageNavSimple',
        );

        if (pageNavElements.isNotEmpty) {
          final currentPageElement = bodyContent.first
              .getElementsByClassName(
                'pageNavSimple-el pageNavSimple-el--current',
              )
              .first;

          final pageText = currentPageElement.innerHtml.trim();

          // Extract "X of Y" format
          final pageNumbers = pageText
              .replaceAll(RegExp(r'[^\d\s]'), '')
              .trim()
              .split(RegExp(r'\s+'));

          if (pageNumbers.length >= 2) {
            currentPage = int.tryParse(pageNumbers[0]) ?? 1;
            totalPage = int.tryParse(pageNumbers[1]) ?? 1;
          }
        }
      }
    } catch (e) {
      print('Error parsing pagination: $e');
    }

    // Parse threads
    final threads = _parseThreads(document);

    return ThreadListData(
      threads: threads,
      currentPage: currentPage,
      totalPage: totalPage,
      ableToPost: ableToPost,
      prefixList: prefixList,
      forumUrl: forumUrl,
      csrfToken: csrfToken,
      userNotification: userNotification,
    );
  }

  /// Parse individual threads
  List<ThreadModel> _parseThreads(Document document) {
    final threads = <ThreadModel>[];

    try {
      final bodyContent = document.getElementsByClassName('p-body-content');

      if (bodyContent.isEmpty) return threads;

      final threadElements = bodyContent.first.getElementsByClassName(
        'structItem structItem--thread',
      );

      for (var element in threadElements) {
        try {
          // Check sticky
          final isSticky = element
              .getElementsByClassName(
                'structItem-status structItem-status--sticky',
              )
              .isNotEmpty;

          // Check locked
          final isLocked = element
              .getElementsByClassName(
                'structItem-status structItem-status--locked',
              )
              .isNotEmpty;

          // Parse title and prefix
          String title = '';
          String prefix = '';
          String? link;

          final titleElement = element
              .getElementsByClassName('structItem-title')
              .first;
          final titleLinks = titleElement.getElementsByTagName('a');
          final avatarUrl = element
              .getElementsByClassName('structItem-iconContainer')
              .first
              .getElementsByTagName('img')
              .firstOrNull
              ?.attributes['src'];

          if (titleLinks.length > 1) {
            // Has prefix
            prefix = titleLinks[0].text.trim();
            final fullTitle = titleElement.text.trim();
            title = fullTitle
                .replaceAll(prefix, '')
                .trim()
                .replaceAll(RegExp(r'\s+'), ' ');
            link = titleLinks[1].attributes['href'];
          } else if (titleLinks.isNotEmpty) {
            // No prefix
            title = titleElement.text.trim().replaceAll(RegExp(r'\s+'), ' ');
            link = titleLinks[0].attributes['href'];
          }

          if (link == null || title.isEmpty) continue;

          // Check if unread
          final isRead = link.contains('/unread');

          // Parse author
          final authorName = element.attributes['data-author'] ?? 'Unknown';

          // Parse reply count
          int replyCount = 0;
          try {
            final pairsElement = element.getElementsByClassName(
              'pairs pairs--justified',
            );
            if (pairsElement.isNotEmpty) {
              final ddElement = pairsElement.first
                  .getElementsByTagName('dd')
                  .first;
              final replyText = ddElement.innerHtml.trim().replaceAll(',', '');
              replyCount = int.tryParse(replyText) ?? 0;
            }
          } catch (e) {
            print('Error parsing reply count: $e');
          }

          // Parse last post date
          String? lastPostDate;
          try {
            final dateElement = element.getElementsByClassName(
              'structItem-latestDate u-dt',
            );
            if (dateElement.isNotEmpty) {
              lastPostDate = dateElement.first.innerHtml.trim();
            }
          } catch (e) {
            print('Error parsing date: $e');
          }

          // Generate thread ID from link
          final threadId = _extractThreadId(link);

          threads.add(
            ThreadModel(
              id: threadId,
              title: title,
              prefix: prefix,
              link: link.startsWith('http') ? link : '${Env.baseUrl}$link',
              authorName: authorName,
              isSticky: isSticky,
              isLocked: isLocked,
              isRead: isRead,
              replyCount: replyCount,
              lastPostDate: lastPostDate,
              avatarUrl: avatarUrl,
            ),
          );
        } catch (e) {
          print('Error parsing thread: $e');
          continue;
        }
      }
    } catch (e) {
      print('Error parsing threads: $e');
    }

    return threads;
  }

  String _extractThreadId(String url) {
    final regex = RegExp(r'\. (\d+)/?$');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? url.hashCode.toString();
  }
}

/// Data class for thread list response
class ThreadListData {
  final List<ThreadModel> threads;
  final int currentPage;
  final int totalPage;
  final bool ableToPost;
  final List<PrefixModel> prefixList;
  final String? forumUrl;
  final String? csrfToken;
  final UserNotificationModel userNotification;

  ThreadListData({
    required this.threads,
    required this.currentPage,
    required this.totalPage,
    required this.ableToPost,
    required this.prefixList,
    this.forumUrl,
    this.csrfToken,
    required this.userNotification,
  });
}
