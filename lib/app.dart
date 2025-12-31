import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/registrasi/presentation/pages/registrasi_list_page.dart';
import 'features/tagihan/presentation/pages/tagihan_list_page.dart';
import 'features/pasien/presentation/pages/pasien_list_page.dart';

/// Main application widget.
class HomeCareApp extends StatelessWidget {
  const HomeCareApp({super.key, required this.prefs, required this.apiClient});

  final SharedPreferences prefs;
  final ApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Provide API client to all descendants
        RepositoryProvider<ApiClient>.value(value: apiClient),
        RepositoryProvider<SharedPreferences>.value(value: prefs),
      ],
      child: MultiBlocProvider(
        providers: [
          // Auth BLoC - global authentication state
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(apiClient: apiClient)
                  ..add(const CheckAuthStatusEvent()),
          ),
        ],
        child: MaterialApp(
          title: 'HomeCare - RS Pertamina Balikpapan',
          debugShowCheckedModeBanner: false,

          // Theme configuration
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,

          // Use BlocBuilder for auth-based routing
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading || state is AuthInitial) {
                return const _SplashScreen();
              } else if (state is Authenticated) {
                return const DashboardPage();
              } else {
                return const LoginPage();
              }
            },
          ),

          // Route configuration
          onGenerateRoute: _generateRoute,
        ),
      ),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const DashboardPage(),
          settings: settings,
        );
      case '/registrasi':
        return MaterialPageRoute(
          builder: (_) => const RegistrasiListPage(),
          settings: settings,
        );
      case '/tagihan':
        return MaterialPageRoute(
          builder: (_) => const TagihanListPage(),
          settings: settings,
        );
      case '/pasien':
        return MaterialPageRoute(
          builder: (_) => const PasienListPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const _NotFoundPage(),
          settings: settings,
        );
    }
  }
}

/// Splash screen shown during auth check.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_hospital_rounded, size: 80, color: Colors.white),
            SizedBox(height: 24),
            Text(
              'HomeCare',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'RS Pertamina Balikpapan',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 48),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder page for unimplemented routes.
class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
      body: const Center(
        child: Text('Halaman yang Anda cari tidak ditemukan.'),
      ),
    );
  }
}
