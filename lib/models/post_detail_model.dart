import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_detail_model.freezed.dart';
part 'post_detail_model.g.dart';

@freezed
abstract class PostDetailModel with _$PostDetailModel {
  const factory PostDetailModel({
    required String id,
    required String author,
    required String authorLink,
    String? avatarUrl,
    String? avatarColor1,
    String? avatarColor2,
    required String content,
    required String userTitle,
    required String postNumber,
    DateTime? postTime,
    String? postDate,
    @Default(false) bool isNewPost,
    String? signature,
    String? lastEdit,

    // Reactions
    @Default('') String reactionNames,
    @Default('') String reactionImages,
    @Default(0) int myReaction, // 0: none, 1: like, 2: other
    // Permissions
    @Default(false) bool canEdit,
    @Default(false) bool canDelete,
    @Default(false) bool isIgnored,
  }) = _PostDetailModel;

  factory PostDetailModel.fromJson(Map<String, dynamic> json) =>
      _$PostDetailModelFromJson(json);
}
