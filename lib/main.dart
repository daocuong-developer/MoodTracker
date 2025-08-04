import 'package:flutter/material.dart';
import 'package:mood_tracker/db/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'page/main_app_page.dart';
import 'page/login_page.dart';
import 'page/splash_screen.dart';
import 'page/notification_helper.dart';
import 'package:provider/provider.dart';
import 'page/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final dbHelper = DatabaseHelper();
  await dbHelper.insertSampleEmotionTypes();
  await dbHelper.insertSampleSuggestions();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Mood Tracker',
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
      },
    );
  }
}
