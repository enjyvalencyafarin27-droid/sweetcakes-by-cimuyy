import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseService.instance.database;

  runApp(const SweetcakesApp());
}

class SweetcakesApp extends StatelessWidget {
  const SweetcakesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFE98BAA);

    return ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sweetcakes by Cimuyy',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: pink),
          scaffoldBackgroundColor: const Color(0xFFFFF8FA),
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
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}