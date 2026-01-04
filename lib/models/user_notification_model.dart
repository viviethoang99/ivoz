import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_notification_model.freezed.dart';
part 'user_notification_model.g.dart';

@freezed
abstract class UserNotificationModel with _$UserNotificationModel {
  const factory UserNotificationModel({
    @Default(0) int alertCount,
    @Default(0) int conversationCount,
    @Default(false) bool isLoggedIn,
    String? csrfToken,
  }) = _UserNotificationModel;

  factory UserNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$UserNotificationModelFromJson(json);
}
