import 'package:freezed_annotation/freezed_annotation.dart';

part 'forum_category_model.freezed.dart';
part 'forum_category_model.g.dart';

@freezed
abstract class ForumCategoryModel with _$ForumCategoryModel {
  const factory ForumCategoryModel({
    required String id,
    required String name,
    required String path,
    String? description,
    String? icon,
    @Default(0) int threadCount,
    @Default(0) int postCount,
  }) = _ForumCategoryModel;

  factory ForumCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$ForumCategoryModelFromJson(json);
}
