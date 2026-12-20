
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'screens/auth_gate.dart';
import 'services/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pengaturan SQLite untuk Web (Edge/Chrome)
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi database lokal SQLite
  await DatabaseService.instance.database;

  runApp(const SweetcakesApp());
}

class SweetcakesApp extends StatelessWidget {
  const SweetcakesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color pink = Color(0xFFE98BAA);
    const Color background = Color(0xFFFFF8FA);
    const Color darkPink = Color(0xFFD66F91);

    return ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sweetcakes by Cimuyy',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: pink,
          ),
          scaffoldBackgroundColor: background,

          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFFE5ED),
            centerTitle: true,
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              borderSide: BorderSide(
                color: Color(0xFFF2C6D4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: pink,
                width: 2,
              ),
            ),
          ),

          // Tema tombol utama
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: pink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Tema notifikasi aplikasi
          snackBarTheme: SnackBarThemeData(
            backgroundColor: darkPink,
            contentTextStyle: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const AuthGate(),
      ),
    );
  }
}
