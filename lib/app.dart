import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';

/// Main application widget.
class HomeCareApp extends StatelessWidget {
  const HomeCareApp({
    super.key,
    required this.prefs,
    required this.apiClient,
  });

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
      child: MaterialApp(
        title: 'HomeCare - RS Pertamina Balikpapan',
        debugShowCheckedModeBanner: false,
        
        // Theme configuration
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light, // Can be changed to ThemeMode.system
        
        // Initial route based on auth status
        home: apiClient.isAuthenticated
            ? const DashboardPage()
            : const LoginPage(),
        
        // Route configuration
        onGenerateRoute: _generateRoute,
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
      // Add more routes as features are implemented
      // case '/pasien':
      //   return MaterialPageRoute(
      //     builder: (_) => const PasienListPage(),
      //     settings: settings,
      //   );
      // case '/registrasi':
      //   return MaterialPageRoute(
      //     builder: (_) => const RegistrasiListPage(),
      //     settings: settings,
      //   );
      // case '/tagihan':
      //   return MaterialPageRoute(
      //     builder: (_) => const TagihanListPage(),
      //     settings: settings,
      //   );
      default:
        return MaterialPageRoute(
          builder: (_) => const _NotFoundPage(),
          settings: settings,
        );
    }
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
