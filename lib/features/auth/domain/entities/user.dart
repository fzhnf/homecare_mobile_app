import 'package:equatable/equatable.dart';

/// User entity representing an authenticated user.
class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String email;
  final String? avatar;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [id, name, email, avatar, emailVerifiedAt];

  /// Check if user's email is verified.
  bool get isEmailVerified => emailVerifiedAt != null;
}
