import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

/// User model for API response
@JsonSerializable()
class User {
  final int id;
  final String email;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  final String avatar;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  /// Get full name
  String get fullName => '$firstName $lastName';

  /// Get display name for UI
  String get displayName => fullName;
}
