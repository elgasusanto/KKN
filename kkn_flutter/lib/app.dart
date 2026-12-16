import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class KomposterPintarApp extends StatelessWidget {
  const KomposterPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = AppTheme.light;

    return MaterialApp.router(
      title: 'Komposter Pintar',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        textTheme: baseTheme.textTheme.apply(
          fontFamily: GoogleFonts.poppins().fontFamily,
        ),
      ),
      routerConfig: appRouter,
    );
  }
}
