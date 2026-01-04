import 'package:freezed_annotation/freezed_annotation.dart';
import 'post_model.dart';

part 'thread_detail_model.freezed.dart';
part 'thread_detail_model.g.dart';

@freezed
abstract class ThreadDetailModel with _$ThreadDetailModel {
  const factory ThreadDetailModel({
    required String id,
    required String title,
    required String url,
    required String authorName,
    String? prefix,
    @Default(false) bool isSticky,
    @Default(false) bool isLocked,
    @Default(false) bool canReply,
    @Default(1) int currentPage,
    @Default(1) int totalPage,
    @Default([]) List<PostModel> posts,
    String? csrfToken,
  }) = _ThreadDetailModel;

  factory ThreadDetailModel.fromJson(Map<String, dynamic> json) =>
      _$ThreadDetailModelFromJson(json);
}
