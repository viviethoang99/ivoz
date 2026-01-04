import 'dart:developer';

import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import 'package:dio/dio.dart';
import '../models/post_detail_model.dart';
import '../models/user_notification_model.dart';
import '../network/dio_client.dart';
import 'package:ivoz/env/env.dart';

class UserPostParserService {
  final DioClient _dioClient;

  UserPostParserService(this._dioClient);

  /// Lấy bài viết người dùng từ trang hồ sơ
  Future<UserPostData> fetchUserPosts({
    required String url,
    bool showSignature = true,
    Function(double)? onProgress,
  }) async {
    try {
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
        return _parseUserPosts(document, showSignature);
      }

      throw Exception('Failed to load user posts:  ${response.statusCode}');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout.  Please try again.');
      }
      throw Exception('Error fetching user posts: ${e.message}');
    }
  }

  /// Phân tích tài liệu bài viết của người dùng
  UserPostData _parseUserPosts(Document document, bool showSignature) {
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
        log('Error parsing notifications: $e');
      }
    }

    final userNotification = UserNotificationModel(
      alertCount: alertCount,
      conversationCount: conversationCount,
      isLoggedIn: isLoggedIn,
      csrfToken: csrfToken,
    );

    // Phân tích URL đầy đủ
    String? fullUrl;
    try {
      final metaOgUrl = document
          .getElementsByTagName('head')
          .first
          .getElementsByTagName('meta')
          .firstWhere((element) => element.attributes['property'] == 'og:url');

      fullUrl = metaOgUrl.attributes['content'];

      // Loại bỏ tham số trang
      if (fullUrl != null && fullUrl.contains('page-')) {
        fullUrl = fullUrl.split('page-').first;
      }
    } catch (e) {
      log('Error parsing full URL: $e');
    }

    // Phân tích phân trang
    int currentPage = 1;
    int totalPage = 1;

    try {
      final blockMessages = document.getElementsByClassName(
        'block block--messages',
      );

      if (blockMessages.isNotEmpty) {
        final pageNavElements = blockMessages.first.getElementsByClassName(
          'pageNavSimple',
        );

        if (pageNavElements.isNotEmpty) {
          final currentPageElement = blockMessages.first
              .getElementsByClassName(
                'pageNavSimple-el pageNavSimple-el--current',
              )
              .first;

          final pageText = currentPageElement.innerHtml.trim();

          // Extract current and total page
          currentPage =
              int.tryParse(pageText.replaceAll(RegExp(r'[^0-9]\S*'), '')) ?? 1;
          totalPage =
              int.tryParse(pageText.replaceAll(RegExp(r'\S*[^0-9]'), '')) ?? 1;
        }
      }
    } catch (e) {
      log('Error parsing pagination: $e');
    }

    // Phân tích bài viết
    final posts = _parsePosts(document, showSignature, isLoggedIn);

    return UserPostData(
      posts: posts,
      currentPage: currentPage,
      totalPage: totalPage,
      fullUrl: fullUrl,
      csrfToken: csrfToken,
      userNotification: userNotification,
    );
  }

  /// Phân tích từng bài viết
  List<PostDetailModel> _parsePosts(
    Document document,
    bool showSignature,
    bool isLoggedIn,
  ) {
    final posts = <PostDetailModel>[];

    try {
      final blockMessages = document.getElementsByClassName(
        'block block--messages',
      );
      if (blockMessages.isEmpty) return posts;

      final messageElements = blockMessages.first.getElementsByClassName(
        'message message--post js-post js-inlineModContainer',
      );

      for (var element in messageElements) {
        try {
          // Bỏ qua bài viết bị ẩn
          if (element.attributes['class']?.contains('is-ignored') ?? false) {
            continue;
          }

          // Phân tích ID bài viết
          final postId = element.attributes['id']?.split('t-').last ?? '';

          // Phân tích nội dung bài viết
          String postContent = '';
          try {
            final messageBodyElement = element
                .getElementsByClassName('message-body js-selectToQuote')
                .first;
            postContent = messageBodyElement.outerHtml;

            // Xử lý nội dung bị ẩn
            element
                .getElementsByClassName(
                  'bbCodeBlock-expandContent js-expandContent is-ignored',
                )
                .forEach((ignoredElement) {
                  postContent = postContent.replaceAll(
                    ignoredElement.outerHtml,
                    '',
                  );

                  final ignoredNotice = element.getElementsByClassName(
                    'messageNotice messageNotice--ignored',
                  );
                  if (ignoredNotice.isNotEmpty) {
                    postContent = postContent.replaceAll(
                      ignoredNotice.first.outerHtml,
                      'You are ignoring content by this member',
                    );
                  }
                });
          } catch (e) {
            log('Error parsing post content:  $e');
          }

          // Phân tích lần chỉnh sửa cuối
          String? lastEdit;
          try {
            final lastEditElements = element.getElementsByClassName(
              'message-lastEdit',
            );
            if (lastEditElements.isNotEmpty) {
              lastEdit = _fixLastEditPost(lastEditElements.first.text);
              postContent += lastEdit;
            }
          } catch (e) {
            log('Error parsing last edit: $e');
          }

          // Phân tích chữ ký
          String? signature;
          if (showSignature) {
            try {
              final signatureElements = element.getElementsByClassName(
                'message-signature',
              );
              if (signatureElements.isNotEmpty) {
                final bbWrapper = signatureElements.first
                    .getElementsByClassName('bbWrapper');
                if (bbWrapper.isNotEmpty) {
                  signature = '<hr>${bbWrapper.first.innerHtml}';
                }
              }
            } catch (e) {
              log('Error parsing signature: $e');
            }
          }

          // Phân tích thông tin người dùng
          String userName = 'Unknown';
          String userLink = '';
          String userTitle = '';
          String? avatarUrl;
          String? avatarColor1;
          String? avatarColor2;

          try {
            final userCellElements = element.getElementsByClassName(
              'message-cell message-cell--user',
            );

            if (userCellElements.isNotEmpty) {
              final userCell = userCellElements.first;

              // Tên người dùng và liên kết
              final userLinks = userCell.getElementsByTagName('a');
              if (userLinks.length > 1) {
                userName = userLinks[1].text.trim();
                userLink = userLinks[1].attributes['href'] ?? '';
              }

              // Danh hiệu người dùng
              final userTitleElements = userCell.getElementsByClassName(
                'userTitle message-userTitle',
              );
              if (userTitleElements.isNotEmpty) {
                userTitle = userTitleElements.first.innerHtml;
              }

              // Ảnh đại diện
              final avatarElements = element.getElementsByClassName(
                'avatar avatar--m',
              );
              if (avatarElements.isNotEmpty) {
                final avatarElement = avatarElements.first;
                final imgElements = avatarElement.getElementsByTagName('img');

                if (imgElements.isNotEmpty) {
                  avatarUrl = imgElements.first.attributes['src'];
                  if (avatarUrl != null && !avatarUrl.startsWith('http')) {
                    avatarUrl = '${Env.baseUrl}$avatarUrl';
                  }
                } else {
                  // Phân tích màu avatar từ style
                  final style = avatarElement.attributes['style'] ?? '';
                  final colors = style.split('#');
                  if (colors.length >= 3) {
                    avatarColor1 = '0xFFF${colors[1].split(';').first}';
                    avatarColor2 = '0xFFF${colors[2]}';
                  }
                }
              }
            }
          } catch (e) {
            log('Error parsing user info: $e');
          }

          // Phân tích ngày đăng
          String postDate = '';
          try {
            final dateElements = element.getElementsByClassName('u-concealed');
            if (dateElements.isNotEmpty) {
              postDate = dateElements.first.text.trim();
            }
          } catch (e) {
            log('Error parsing post date: $e');
          }

          // Phân tích số thứ tự bài viết
          String postNumber = '0';
          try {
            final attributionElements = element.getElementsByClassName(
              'message-attribution-opposite message-attribution-opposite--list',
            );

            if (attributionElements.isNotEmpty) {
              final links = attributionElements.first.getElementsByTagName('a');
              final linkIndex = isLoggedIn ? 2 : 1;

              if (links.length > linkIndex) {
                postNumber = links[linkIndex].innerHtml.trim();
              }
            }
          } catch (e) {
            log('Error parsing post number: $e');
          }

          // Phân tích phản ứng
          String reactionNames = '';
          String reactionImages = '';
          int myReaction = 0;

          try {
            final reactionBarElements = element.getElementsByClassName(
              'reactionsBar-link',
            );

            if (reactionBarElements.isNotEmpty) {
              reactionNames = reactionBarElements.first.innerHtml.replaceAll(
                RegExp(r'<[^>]*>'),
                '',
              );

              // Kiểm tra người dùng đã phản ứng chưa
              final hasReactionElements = element.getElementsByClassName(
                'has-reaction',
              );
              if (hasReactionElements.isNotEmpty) {
                final reactionImg = hasReactionElements.first
                    .getElementsByTagName('img');
                if (reactionImg.isNotEmpty) {
                  final reactionTitle = reactionImg.first.attributes['title'];
                  myReaction = reactionTitle == 'Ưng' ? 1 : 2;
                }
              }

              // Phân tích hình ảnh phản ứng
              final reactionSummaryElements = element.getElementsByClassName(
                'reactionSummary',
              );
              for (var summaryElement in reactionSummaryElements) {
                final reactionElements = summaryElement.getElementsByClassName(
                  'reaction reaction--small',
                );

                for (var reactionElement in reactionElements) {
                  final reactionId =
                      reactionElement.attributes['data-reaction-id'] ?? '';
                  reactionImages += reactionId;
                }
              }
            }
          } catch (e) {
            log('Error parsing reactions: $e');
          }

          // Kiểm tra bài viết mới
          final isNewPost = element
              .getElementsByClassName('message-newIndicator')
              .isNotEmpty;

          // Kết hợp nội dung với chữ ký
          final fullContent = postContent + (signature ?? '');

          posts.add(
            PostDetailModel(
              id: postId,
              author: userName,
              authorLink: userLink.startsWith('http')
                  ? userLink
                  : '${Env.baseUrl}$userLink',
              avatarUrl: avatarUrl,
              avatarColor1: avatarColor1,
              avatarColor2: avatarColor2,
              content: fullContent,
              userTitle: userTitle,
              postNumber: postNumber,
              postDate: postDate,
              isNewPost: isNewPost,
              signature: signature,
              lastEdit: lastEdit,
              reactionNames: reactionNames,
              reactionImages: reactionImages,
              myReaction: myReaction,
            ),
          );
        } catch (e) {
          log('Error parsing post: $e');
          continue;
        }
      }
    } catch (e) {
      log('Error parsing posts: $e');
    }

    return posts;
  }

  /// Định dạng văn bản lần chỉnh sửa cuối
  String _fixLastEditPost(String text) {
    // Thực hiện logic định dạng cho phần chỉnh sửa cuối
    return '<p><em>$text</em></p>';
  }
}

/// Lớp dữ liệu cho phản hồi bài viết người dùng
class UserPostData {
  final List<PostDetailModel> posts;
  final int currentPage;
  final int totalPage;
  final String? fullUrl;
  final String? csrfToken;
  final UserNotificationModel userNotification;

  UserPostData({
    required this.posts,
    required this.currentPage,
    required this.totalPage,
    this.fullUrl,
    this.csrfToken,
    required this.userNotification,
  });
}
