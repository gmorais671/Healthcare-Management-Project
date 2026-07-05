import 'package:dio/dio.dart';
import 'package:healthcare_management_platform/data/models/auth_response.dart';
import 'package:healthcare_management_platform/data/models/user.dart';
import 'package:healthcare_management_platform/data/providers/auth_provider.dart';

class AuthRepository {

  final AuthProvider _authProvider;

  AuthRepository(this._authProvider);

  Future<AuthResponse> login(String email, String password) async {
    try{
      final response = await _authProvider.login(email, password);

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {

      final errorMessage = e.response?.data['message'] ?? 'An expected error ocurred';
      throw Exception(errorMessage);
    }
  }

  Future<User> getMe() async {
    final response = await _authProvider.getMe();

    return User.fromJson(response.data as Map<String, dynamic>);
  }
}
