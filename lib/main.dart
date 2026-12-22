import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app/data/services/device_service.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'firebase_options.dart';

// Palet Warna Design System Baru
const Color primaryGreen = Color(0xFF163A28);
const Color secondaryGreen = Color(0xFF2D7A53);
const Color whatsappGreen = Color(0xFF25D366);
const Color bgCreamGreen = Color(0xFFF7FAF7);
const Color pastelMint = Color(0xFFCBEAD8);
const Color pastelPistachio = Color(0xFFE4F2C8);
const Color pastelSeafoam = Color(0xFFCFEBE8);
const Color pastelPeach = Color(0xFFF9DEC9);
const Color textSecondary = Color(0xFF546B5E);
const Color borderSubtle = Color(0xFFDDE7E0);
const Color dangerRed = Color(0xFFDC2626);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Aktifkan SQLite Web (IndexedDB) saat dijalankan di Chrome
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Notifikasi lokal hanya dijalankan di Android/iOS
  if (!kIsWeb) {
    try {
      await DeviceService().initNotifications();
    } catch (e) {
      debugPrint('Inisialisasi notifikasi dilewati: $e');
    }
  }

  runApp(const BukuWarungApp());
}

class BukuWarungApp extends StatelessWidget {
  const BukuWarungApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BukuWarung - Utang Piutang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bgCreamGreen,
        colorScheme: const ColorScheme.light(
          primary: primaryGreen,
          onPrimary: Colors.white,
          secondary: secondaryGreen,
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: primaryGreen,
          error: dangerRed,
          outline: borderSubtle,
        ),
        textTheme: TextTheme(
          displayMedium: GoogleFonts.plusJakartaSans(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.56,
            color: primaryGreen,
          ),
          headlineSmall: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.25,
            letterSpacing: -0.3,
            color: primaryGreen,
          ),
          titleMedium: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.3,
            letterSpacing: -0.16,
            color: primaryGreen,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: primaryGreen,
          ),
          bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: textSecondary,
          ),
          labelMedium: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: 0.24,
            color: primaryGreen,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: bgCreamGreen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: primaryGreen,
          ),
          iconTheme: const IconThemeData(color: primaryGreen, size: 20),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            minimumSize: const Size(0, 48),
            shape: const StadiumBorder(),
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.24,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: primaryGreen,
            side: const BorderSide(color: borderSubtle, width: 1),
            minimumSize: const Size(0, 48),
            shape: const StadiumBorder(),
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: textSecondary,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: borderSubtle),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: borderSubtle),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: secondaryGreen, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: dangerRed),
          ),
        ),
      ),
      initialRoute: AppRoutes.SPLASH,
      getPages: AppPages.pages,
    );
  }
}