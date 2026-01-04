import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_category_model.freezed.dart';
part 'home_category_model.g.dart';

@freezed
abstract class HomeCategoryModel with _$HomeCategoryModel {
  const factory HomeCategoryModel({
    required String header,
    required String subHeader,
    required String linkSubHeader,
    required String threads,
    required String messages,
    int? threadCount,
    int? messageCount,
  }) = _HomeCategoryModel;

  factory HomeCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$HomeCategoryModelFromJson(json);
}
