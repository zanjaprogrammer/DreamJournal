import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/dream_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/journal_list_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/form_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/audio_screen.dart';
import 'screens/wbtb_setup_screen.dart';
import 'screens/login_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/dream_entry.dart';

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  await Hive.initFlutter();
  Hive.registerAdapter(DreamEntryAdapter());
  // Open the box here to ensure it's ready before provider uses it
  await Hive.openBox<DreamEntry>('dream_journal_box');
  
  // Set window size for desktop to simulate mobile
  if (!kIsWeb && (Platform.isFuchsia || Platform.isLinux || Platform.isMacOS || Platform.isWindows)) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(400, 800),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const DreamJournalApp());
}

class DreamJournalApp extends StatelessWidget {
  const DreamJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DreamProvider()),
      ],
      child: MaterialApp(
        title: 'Dream Journal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          primaryColor: const Color(0xFF6A0DAD), // Deep Purple
          scaffoldBackgroundColor: const Color(0xFF120E16), // Very dark purple/black
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF9D4EDD),
            secondary: Color(0xFFE0AAFF),
            surface: Color(0xFF1E1A24),
          ),
          textTheme: GoogleFonts.poppinsTextTheme(
            Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
          ),
          useMaterial3: true,
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        initialRoute: '/',

        builder: (context, child) {
          // Use defaultTargetPlatform for more reliable desktop detection
          // We include kIsWeb here because we want this layout on Web too if it's running on a desktop browser
          final isDesktop = (defaultTargetPlatform == TargetPlatform.macOS || 
                             defaultTargetPlatform == TargetPlatform.linux || 
                             defaultTargetPlatform == TargetPlatform.windows) || 
                             kIsWeb; // Treat all web builds as potentially needing this constraint if not on mobile

          if (isDesktop) {
            return Scaffold(
              backgroundColor: Colors.black, // Black bars from Scaffold
              body: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: ClipRect(
                    child: child ?? const SizedBox(),
                  ),
                ),
              ),
            );
          }
          return child ?? const SizedBox();
        },

        routes: {
          '/': (context) => const DashboardScreen(),
          '/journal': (context) => const JournalListScreen(),
          '/detail': (context) => const DetailScreen(),
          '/form': (context) => const FormScreen(),
          '/stats': (context) => const StatsScreen(),
          '/audio': (context) => const AudioScreen(),
          '/wbtb': (context) => const WBTBSetupScreen(),
          '/login': (context) => const LoginScreen(),
        },
      ),
    );
  }
}
