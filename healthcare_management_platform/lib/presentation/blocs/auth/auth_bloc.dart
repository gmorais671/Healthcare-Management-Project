import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:healthcare_management_platform/core/auth_event_bus.dart';
import 'package:healthcare_management_platform/data/repositories/auth_repository.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_event.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final SharedPreferences prefs;
  final Dio dio;

  static const _tokenKey = 'token';
  static const _userKey = 'user';

  StreamSubscription<AuthBusEvent>? _authBusSubscription;

  AuthBloc(this._authRepository, this.prefs, this.dio) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);

    _authBusSubscription = AuthEventBus().stream.listen((event) {
      if (event == AuthBusEvent.unauthorized) {
        add(LogoutRequested());
      }
    });
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      final localToken = prefs.getString(_tokenKey);

      if (localToken == null || localToken.isEmpty) {
        emit(Unauthenticated());
        return;
      }

      dio.options.headers['Authorization'] = 'Bearer $localToken';

      final userFromApi = await _authRepository.getMe();

      await prefs.setString(_userKey, jsonEncode(userFromApi.toJson()));
      emit(Authenticated(user: userFromApi, token: localToken));
    } catch (e) {
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      dio.options.headers.remove('Authorization');
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final response = await _authRepository.login(
        event.email,
        event.password,
      );

      await prefs.setString(_tokenKey, response.accessToken);
      await prefs.setString(_userKey, jsonEncode(response.user.toJson()));

      dio.options.headers['Authorization'] = 'Bearer ${response.accessToken}';

      emit(Authenticated(user: response.user, token: response.accessToken));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    dio.options.headers.remove('Authorization');
    emit(Unauthenticated());
  }

  @override
  Future<void> close() {
    _authBusSubscription?.cancel();
    return super.close();
  }
}
