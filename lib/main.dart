import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/network/api_client.dart';

/// Application entry point - Composition Root.
/// All dependencies are created here and passed down via constructors.
void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale data for Indonesian formatting
  await initializeDateFormatting('id_ID', null);

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize dependencies
  final prefs = await SharedPreferences.getInstance();

  // Create API client
  final apiClient = ApiClient(
    prefs: prefs,
    // TODO: Update with your actual API URL
    baseUrl: 'http://10.0.2.2:8000/api/v1',
    enableLogging: false, // Set to false in production
  );

  // Run the app with dependencies
  runApp(HomeCareApp(prefs: prefs, apiClient: apiClient));
}
