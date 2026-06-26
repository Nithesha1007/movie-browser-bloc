// lib/main.dart
//
// Entry point for Movie Explorer.
//
// Key decisions:
//   • No BLocProvider here — the MovieBloc is scoped to MovieListScreen so it
//     lives and dies with that screen (correct lifecycle).
//   • ThemeData is provided at the MaterialApp level so every widget inherits it.
//   • debugShowCheckedModeBanner is off for clean screenshots.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'screens/movie_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait orientation for the movie card grid layout
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Make the status bar transparent so the backdrop bleeds through
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MovieExplorerApp());
}

class MovieExplorerApp extends StatelessWidget {
  const MovieExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MovieListScreen(),
    );
  }
}
