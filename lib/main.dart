import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'src/features/ocr/presentation/pages/ocr_home_page.dart';

void main() {
  runApp(const ProviderScope(child: OcrApp()));
}

class OcrApp extends StatelessWidget {
  const OcrApp({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = GoogleFonts.plusJakartaSansTextTheme();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vision OCR Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C5C),
          brightness: Brightness.light,
        ),
        textTheme: textTheme,
        useMaterial3: true,
      ),
      home: const OcrHomePage(),
    );
  }
}
