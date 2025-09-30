import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'user.dart';

part 'simple_user.g.dart';

/// Simple User model for UI display
@HiveType(typeId: 0)
class SimpleUser extends Equatable {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String email;
  @HiveField(3)
  final String avatar;

  const SimpleUser({
    required this.id,
    required this.name,
    required this.email,
    required this.avatar,
  });

  /// Create SimpleUser from API User
  factory SimpleUser.fromApiUser(User apiUser) {
    return SimpleUser(
      id: apiUser.id,
      name: apiUser.displayName,
      email: apiUser.email,
      avatar: apiUser.avatar,
    );
  }

  SimpleUser copyWith({int? id, String? name, String? email, String? avatar}) {
    return SimpleUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
    );
  }

  /// Convert to JSON for caching
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'avatar': avatar};
  }

  /// Create from JSON for caching
  factory SimpleUser.fromJson(Map<String, dynamic> json) {
    return SimpleUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatar: json['avatar'],
    );
  }

  @override
  List<Object?> get props => [id, name, email, avatar];
}
