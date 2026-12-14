import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/pages/home_page.dart';

/// De root-widget: stelt het thema in en toont de startpagina.
class StepireApp extends StatelessWidget {
  const StepireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stepire',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomePage(),
    );
  }
}
