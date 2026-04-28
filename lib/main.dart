import 'package:flutter/material.dart';
import 'package:projectuas2/halaman/login_page.dart';
import 'package:projectuas2/tema/tema_gelap.dart';
import 'package:projectuas2/tema/tema_terang.dart';
import 'package:provider/provider.dart';
import 'package:projectuas2/tema/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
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
      title: 'Apotek Inventory',
      theme: LightTheme.theme,
      darkTheme: DarkTheme.theme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
