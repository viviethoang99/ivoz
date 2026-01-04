import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_model.freezed.dart';
part 'post_model.g.dart';

@freezed
abstract class PostModel with _$PostModel {
  const factory PostModel({
    required String id,
    required String author,
    String? avatarUrl,
    required String content,
    DateTime? postTime,
    @Default(0) int likeCount,
    @Default(0) int postNumber,
    String? signature,
    int? userPostCount,
    DateTime? userJoinDate,
    @Default(false) bool canEdit,
    @Default(false) bool canDelete,
  }) = _PostModel;

  factory PostModel.fromJson(Map<String, dynamic> json) =>
      _$PostModelFromJson(json);
}
