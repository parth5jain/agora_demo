import 'package:json_annotation/json_annotation.dart';
import 'user.dart';
import 'support.dart';

part 'user_list_response.g.dart';

/// User list response model for reqres.in API
@JsonSerializable()
class UserListResponse {
  final int page;
  @JsonKey(name: 'per_page')
  final int perPage;
  final int total;
  @JsonKey(name: 'total_pages')
  final int totalPages;
  final List<User> data;
  final Support support;

  const UserListResponse({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.data,
    required this.support,
  });

  factory UserListResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return UserListResponse(
        page: json['page'] as int,
        perPage: json['per_page'] as int,
        total: json['total'] as int,
        totalPages: json['total_pages'] as int,
        data:
            (json['data'] as List<dynamic>)
                .map(
                  (userJson) => User.fromJson(userJson as Map<String, dynamic>),
                )
                .toList(),
        support: Support.fromJson(json['support'] as Map<String, dynamic>),
      );
    } else {
      throw ArgumentError('Expected Map, got ${json.runtimeType}');
    }
  }

  Map<String, dynamic> toJson() => _$UserListResponseToJson(this);
}
