import 'dart:developer';

import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import 'package:dio/dio.dart';
import '../models/home_category_model.dart';
import '../models/user_notification_model.dart';
import '../network/dio_client.dart';
import 'package:ivoz/env/env.dart';

class HomeParserService {
  final DioClient _dioClient;

  HomeParserService(this._dioClient);

  /// Fetch và parse trang chủ
  Future<HomePageData> fetchHomePage({
    required Function(double) onProgress,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        '/',
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            onProgress(progress);
          }
        },
      );

      if (response.statusCode == 200) {
        final document = html_parser.parse(response.data);
        return _parseHomePage(document);
      }

      throw Exception('Failed to load home page:  ${response.statusCode}');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout.  Please try again.');
      }
      throw Exception('Error fetching home page: ${e.message}');
    }
  }

  /// Parse toàn bộ trang chủ
  HomePageData _parseHomePage(Document document) {
    final htmlElement = document.getElementsByTagName('html').first;

    // Parse CSRF token
    final csrfToken = htmlElement.attributes['data-csrf'];

    // Parse login status
    final isLoggedIn = htmlElement.attributes['data-logged-in'] == 'true';

    // Parse notifications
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
        log('Error parsing notifications: $e');
      }
    }

    final userNotification = UserNotificationModel(
      alertCount: alertCount,
      conversationCount: conversationCount,
      isLoggedIn: isLoggedIn,
      csrfToken: csrfToken,
    );

    // Parse categories
    final categories = _parseCategories(document);

    return HomePageData(
      userNotification: userNotification,
      categories: categories,
    );
  }

  /// Parse danh sách categories
  List<HomeCategoryModel> _parseCategories(Document document) {
    final categories = <HomeCategoryModel>[];

    try {
      final blockElements = document.getElementsByClassName(
        'block block--category block--category',
      );

      for (var blockElement in blockElements) {
        try {
          // Get header
          final headerElements = blockElement.getElementsByTagName('a');
          if (headerElements.isEmpty) continue;

          final header = _decodeHtml(headerElements.first.innerHtml);

          // Get node bodies
          final nodeBodyElements = blockElement.getElementsByClassName(
            'node-body',
          );

          for (var nodeElement in nodeBodyElements) {
            try {
              final subHeaderElement = nodeElement
                  .getElementsByTagName('a')
                  .first;
              final subHeader = _decodeHtml(subHeaderElement.innerHtml.trim());
              final linkSubHeader = subHeaderElement.attributes['href'] ?? '';

              // Parse stats
              final pairsElements = nodeElement.getElementsByClassName(
                'pairs pairs--inline',
              );

              String threads = 'Threads: 0';
              String messages = 'Messages: 0';
              int? threadCount;
              int? messageCount;

              if (pairsElements.isNotEmpty) {
                final ddElements = pairsElements
                    .map((e) => e.getElementsByTagName('dd'))
                    .expand((element) => element)
                    .toList();

                if (ddElements.isNotEmpty) {
                  final threadText = ddElements[0].innerHtml.trim();
                  threadCount = _parseNumber(threadText);
                  threads = 'Threads: $threadText';
                }

                if (ddElements.length > 1) {
                  final messageText = ddElements[1].innerHtml.trim();
                  messageCount = _parseNumber(messageText);
                  messages = 'Messages: $messageText';
                }
              }

              categories.add(
                HomeCategoryModel(
                  header: header,
                  subHeader: subHeader,
                  linkSubHeader: linkSubHeader.startsWith('http')
                      ? linkSubHeader
                      : '${Env.baseUrl}$linkSubHeader',
                  threads: threads,
                  messages: messages,
                  threadCount: threadCount,
                  messageCount: messageCount,
                ),
              );
            } catch (e) {
              print('Error parsing node body: $e');
              continue;
            }
          }
        } catch (e) {
          print('Error parsing block:  $e');
          continue;
        }
      }
    } catch (e) {
      print('Error parsing categories: $e');
    }

    return categories;
  }

  /// Decode HTML entities
  String _decodeHtml(String html) {
    return html
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
  }

  /// Parse number from string
  int _parseNumber(String text) {
    final cleanText = text.replaceAll(RegExp(r'[^\d]'), '');
    return int.tryParse(cleanText) ?? 0;
  }
}

/// Data class cho HomePage
class HomePageData {
  final UserNotificationModel userNotification;
  final List<HomeCategoryModel> categories;

  HomePageData({required this.userNotification, required this.categories});
}
