import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:healthcare_management_platform/core/auth_event_bus.dart';

final apiClientProvider = Provider<Dio>((ref) {
  throw UnimplementedError('Override apiClientProvider no ProviderScope');
});

class ApiInterceptor extends Interceptor {
  final SharedPreferences prefs;

  ApiInterceptor({required this.prefs});
  
  @override
  void onRequest(
    RequestOptions options, 
    RequestInterceptorHandler handler
  ) async {

    final token = prefs.getString('token');

    if(token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      options.headers.remove('Authorization');
    }

    log('[DEBUG] Token lido: ${token.toString()}');

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      AuthEventBus().fire(AuthBusEvent.unauthorized);
    }
    return handler.next(err);
  }
}
