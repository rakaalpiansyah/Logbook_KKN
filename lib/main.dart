import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:logbook/core/constants.dart';
import 'package:logbook/core/theme.dart';
import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/presentation/screens/dashboard_screen.dart';

/// Entry point for the Logbook KKN application.
///
/// Initialises Hive local database, registers type adapters, opens required
/// boxes, and launches the app with a premium dark theme.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for consistent UI
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Transparent status bar for glassmorphism effect
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.backgroundDark,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // ─── Hive Initialisation ──────────────────────────────────────────────
  await Hive.initFlutter();

  // Register type adapters
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(LogbookEntryAdapter());

  // Open required boxes
  await Hive.openBox<UserProfile>(AppConstants.profileBox);
  await Hive.openBox<LogbookEntry>(AppConstants.logbookBox);

  // ─── Locale ───────────────────────────────────────────────────────────
  await initializeDateFormatting('id_ID', null);

  runApp(const LogbookApp());
}

/// Root widget of the Logbook KKN application.
class LogbookApp extends StatelessWidget {
  const LogbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}
