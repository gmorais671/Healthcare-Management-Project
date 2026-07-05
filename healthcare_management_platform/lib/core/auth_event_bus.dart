import 'dart:async';

class AuthEventBus {
  static final AuthEventBus _instance = AuthEventBus._internal();
  factory AuthEventBus() => _instance;
  AuthEventBus._internal();

  final _controller = StreamController<AuthBusEvent>.broadcast();
  Stream<AuthBusEvent> get stream => _controller.stream;

  void fire(AuthBusEvent event) => _controller.add(event);

  void dispose() => _controller.close();
}

enum AuthBusEvent { unauthorized }
