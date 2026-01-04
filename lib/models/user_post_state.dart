import 'package:freezed_annotation/freezed_annotation.dart';
import 'post_detail_model.dart';
import 'user_notification_model.dart';

part 'user_post_state.freezed.dart';

@freezed
abstract class UserPostState with _$UserPostState {
  const factory UserPostState({
    @Default([]) List<PostDetailModel> posts,
    @Default(1) int currentPage,
    @Default(1) int totalPage,
    String? fullUrl,
    String? csrfToken,
    UserNotificationModel? userNotification,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default(0.0) double downloadProgress,
    String? errorMessage,
    @Default(false) bool showMemberSignature,
  }) = _UserPostState;
}