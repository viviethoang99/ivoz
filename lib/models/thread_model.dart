import 'package:freezed_annotation/freezed_annotation.dart';

part 'thread_model.freezed.dart';
part 'thread_model.g.dart';

@freezed
abstract class ThreadModel with _$ThreadModel {
  const factory ThreadModel({
    required String id,
    required String title,
    required String link,
    required String authorName,
    @Default('') String prefix,
    @Default(false) bool isSticky,
    @Default(false) bool isLocked,
    @Default(false) bool isRead,
    @Default(0) int replyCount,
    @Default(0) int viewCount,
    String? lastPostDate,
    String? avatarUrl,
    DateTime? lastPostTime,
  }) = _ThreadModel;

  factory ThreadModel.fromJson(Map<String, dynamic> json) =>
      _$ThreadModelFromJson(json);
}
