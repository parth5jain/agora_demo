import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'user.dart';

part 'login_response.g.dart';

/// Login response model
@JsonSerializable()
class LoginResponse extends Equatable {
  final bool success;
  final String? message;
  final User? user;

  const LoginResponse({required this.success, this.message, this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  @override
  List<Object?> get props => [success, message, user];
}
