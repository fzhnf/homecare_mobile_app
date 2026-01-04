import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/registrasi/data/repositories/registrasi_repository_impl.dart';
import 'features/registrasi/domain/repositories/registrasi_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/tagihan/data/repositories/tagihan_repository_impl.dart';
import 'features/tagihan/domain/repositories/tagihan_repository.dart';
import 'features/laporan/data/repositories/laporan_repository_impl.dart';
import 'features/laporan/domain/repositories/laporan_repository.dart';
import 'features/icd/data/repositories/icd_repository_impl.dart';
import 'features/icd/domain/repositories/icd_repository.dart';
import 'features/tindakan/data/repositories/tindakan_repository_impl.dart';
import 'features/tindakan/domain/repositories/tindakan_repository.dart';
import 'features/pasien/data/repositories/pasien_repository_impl.dart';
import 'features/pasien/domain/repositories/pasien_repository.dart';
import 'features/anamnesa/data/repositories/anamnesa_repository_impl.dart';
import 'features/anamnesa/domain/repositories/anamnesa_repository.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/domain/repositories/dashboard_repository.dart';
import 'features/auth/presentation/bloc/auth_event_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'core/widgets/main_scaffold.dart';
import 'features/registrasi/presentation/pages/registrasi_list_page.dart';
import 'features/tagihan/presentation/pages/tagihan_list_page.dart';
import 'features/pasien/presentation/pages/pasien_list_page.dart';
import 'features/laporan/presentation/pages/laporan_schedule_page.dart';
import 'features/laporan/presentation/pages/laporan_report_page.dart';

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
        RepositoryProvider<RegistrasiRepository>(
          create: (_) => RegistrasiRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<TagihanRepository>(
          create: (_) => TagihanRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<LaporanRepository>(
          create: (_) => LaporanRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<IcdRepository>(
          create: (_) => IcdRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<PasienRepository>(
          create: (_) => PasienRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<AnamnesaRepository>(
          create: (_) => AnamnesaRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (_) => DashboardRepositoryImpl(apiClient: apiClient),
        ),
        RepositoryProvider<TindakanRepository>(
          create: (_) => TindakanRepositoryImpl(apiClient: apiClient),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          // Auth BLoC - global authentication state
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(repository: context.read<AuthRepository>())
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
                return const MainScaffold();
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
      case '/laporan/schedule':
        return MaterialPageRoute(
          builder: (_) => const LaporanSchedulePage(),
          settings: settings,
        );
      case '/laporan/report':
        return MaterialPageRoute(
          builder: (_) => const LaporanReportPage(),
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
