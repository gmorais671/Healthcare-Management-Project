import 'package:equatable/equatable.dart';

class User extends Equatable{
  final String id;
  final String name;
  final String role;

  const User({
    required this.id, 
    required this.name, 
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json){
    final rawId = json['id'] ?? json['userId'] ?? json['user_id'] ?? '';
    final idStr = rawId == null ? '' : rawId.toString();

    final name = (
      json['name'] ??
      json['full_name'] ??
      json['email'] ??
      ''
    ) as String;

    final role = (json['role'] ?? '') as String;

    return User(
      id: idStr, 
      name: name, 
      role: role,
    );
  }

  Map<String, dynamic> toJson() => {
    'id' : id,
    'name' : name,
    'role' : role,
  };

  @override
  List<Object?> get props => [id, name, role];
}
