import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:healthcare_management_platform/core/api_client.dart';
import 'package:healthcare_management_platform/data/providers/auth_provider.dart';
import 'package:healthcare_management_platform/data/repositories/auth_repository.dart';
import 'package:healthcare_management_platform/features/patient/presentation/pages/patient_detail_page.dart';
import 'package:healthcare_management_platform/features/patient/presentation/pages/patient_list_page.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_bloc.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_event.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_state.dart';
import 'package:healthcare_management_platform/presentation/pages/auth_wrapper.dart';

var kDarkColorScheme = ColorScheme.fromSeed(
  seedColor: const Color.fromARGB(255, 34, 215, 221),
  brightness: Brightness.dark,
);

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  final prefs = await SharedPreferences.getInstance();

  final dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  dio.interceptors.add(ApiInterceptor(prefs: prefs));

  final authProvider = AuthProvider(dio);
  final authRepository = AuthRepository(authProvider);

  runApp(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(dio),
      ],
      child: MyApp(
        authRepository: authRepository, 
        prefs: prefs,
        dio: dio,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final SharedPreferences prefs;
  final Dio dio;

  const MyApp({
    Key? key, 
    required this.authRepository, 
    required this.prefs,
    required this.dio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: authRepository,
      child: BlocProvider(
        create: (_) => AuthBloc(authRepository, prefs, dio,)..add(AppStarted()),
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Unauthenticated) {
              navigatorKey.currentState?.pushNamedAndRemoveUntil('/', (route) => false);
            } else if (state is Authenticated) {
              navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (route) => false);
            }
          },
          child: MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'Healthcare Management',
            theme: ThemeData.dark().copyWith(
              colorScheme: kDarkColorScheme,
              scaffoldBackgroundColor: const Color.fromARGB(255, 27, 27, 27),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDarkColorScheme.primaryContainer,
                  foregroundColor: kDarkColorScheme.onPrimaryContainer,
                ),
              ),
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => const AuthWrapper(),
              '/home': (_) => const PatientListPage(),
              '/patient-detail': (ctx) => PatientDetailPage(
                patientId: ModalRoute.of(ctx)!.settings.arguments as String,
              ),
            },
          ),
        ),
      ),
    );
  }
}
