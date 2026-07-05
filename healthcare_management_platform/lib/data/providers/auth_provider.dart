import 'package:dio/dio.dart';

class AuthProvider {
  final Dio _dio;

  static const String _basePath = '/auth';

  AuthProvider(this._dio);

  Future<Response> login(String email, String password) async {
    try{
      final response = await _dio.post(
        '$_basePath/login',
        data: {
          'email': email,
          'password': password,
        }
      );
      return response;
    // ignore: unused_catch_clause
    } on DioException catch (e) {
      rethrow;
    }
  }

  Future<Response> getMe(){
    return _dio.get('$_basePath/me');
  }
}
