import 'package:freezed_annotation/freezed_annotation.dart';
import 'thread_model.dart';
import 'user_notification_model.dart';

part 'thread_list_state.freezed.dart';
part 'thread_list_state.g.dart';

@freezed
abstract class ThreadListState with _$ThreadListState {
  const factory ThreadListState({
    @Default([]) List<ThreadModel> threads,
    @Default(1) int currentPage,
    @Default(1) int totalPage,
    @Default(true) bool ableToPost,
    @Default([]) List<PrefixModel> prefixList,
    String? forumUrl,
    String? csrfToken,
    UserNotificationModel? userNotification,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    String? errorMessage,
  }) = _ThreadListState;
}

@freezed
abstract class PrefixModel with _$PrefixModel {
  const factory PrefixModel({required String value, required String text}) =
      _PrefixModel;

  factory PrefixModel.fromJson(Map<String, dynamic> json) =>
      _$PrefixModelFromJson(json);
}
