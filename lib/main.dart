// Starts the app, connects Firebase, and sets the colors and styles.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'views/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = true;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    firebaseReady = false;
  }

  runApp(TrueFeedApp(firebaseReady: firebaseReady));
}

// App colors (from the UI wireframe: black outlines on white, light gray bars)
const Color ink = Color(0xFF1A1A1A); // near-black text, buttons and outlines
const Color beige = Color(0xFFEDECE8); // light gray top bar
const Color line = Color(0xFFD6D5D0); // soft gray dividers and empty bars
const Color muted = Color(0xFF8C8C8C); // gray secondary text
const BorderSide outline = BorderSide(color: ink, width: 1.5); // bold outline

class TrueFeedApp extends StatelessWidget {
  final bool firebaseReady;

  const TrueFeedApp({super.key, this.firebaseReady = true});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrueFeed',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Prototype colors: near-black buttons on a warm beige/white base
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E8B57),
          primary: ink,
          onPrimary: Colors.white,
          secondaryContainer: beige,
          onSecondaryContainer: ink,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),

        // Black, rounded main buttons (e.g. "Browse feed", "Submit report")
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        // Light outlined buttons (e.g. "Save", "Report")
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: outline,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: ink),
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: ink,
          foregroundColor: Colors.white,
        ),

        // Filter chips: black when selected, white with a border when not
        chipTheme: ChipThemeData(
          showCheckmark: false,
          color: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? ink
                : Colors.white,
          ),
          labelStyle: TextStyle(
            color: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? Colors.white
                  : ink,
            ),
            fontWeight: FontWeight.w600,
          ),
          side: outline,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        snackBarTheme: const SnackBarThemeData(
          backgroundColor: ink,
          behavior: SnackBarBehavior.floating,
        ),

        progressIndicatorTheme: const ProgressIndicatorThemeData(color: ink),

        // Light gray top bar with a black line underneath
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFEDECE8),
          foregroundColor: Color(0xFF1A1A1A),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          shape: Border(bottom: outline),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: outline,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: outline,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: ink, width: 2),
          ),
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: outline,
            ),
          ),

        // Plain bottom nav (no pill): active tab is black + bold, others gray
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFFFFFFFF),
          surfaceTintColor: Colors.transparent,
          indicatorColor: Colors.transparent,
          height: 64,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? ink : muted,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              color: states.contains(WidgetState.selected) ? ink : muted,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.bold
                  : FontWeight.w500,
            ),
          ),
        ),
        ),
      home: AuthGate(firebaseReady: firebaseReady),
    );
    }
}
