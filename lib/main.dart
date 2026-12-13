import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'run_style.dart';
import 'services/run_supabase_service.dart';
import 'views/splash_screen_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_KEY');
  RunService? service;
  if (url.isNotEmpty && key.isNotEmpty) {
    final supabase = await Supabase.initialize(url: url, publishableKey: key);
    service = RunSupabaseService(supabase.client);
  }
  runApp(FlutterRunTrackerApp(service: service));
}

class FlutterRunTrackerApp extends StatelessWidget {
  const FlutterRunTrackerApp({super.key, this.service});
  final RunService? service;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: RunStyle.blue).copyWith(
      primary: RunStyle.blue,
      surface: Colors.white,
      onSurface: RunStyle.ink,
    );
    final base = ThemeData(colorScheme: scheme);
    return MaterialApp(
      title: 'Run Tracker',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: RunStyle.cloud,
        textTheme: GoogleFonts.kanitTextTheme(base.textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: RunStyle.cloud,
          foregroundColor: RunStyle.ink,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          elevation: 0,
          toolbarHeight: 64,
        ),
      ),
      home: SplashScreenUi(service: service),
    );
  }
}
