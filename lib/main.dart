import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'viewmodels/character_viewmodel.dart';
import 'views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RickApp());
}

class RickApp extends StatelessWidget {
  const RickApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF8E57F3);
    final colorScheme = ColorScheme.fromSeed(seedColor: seed);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CharacterViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Rick & Morty MVVM',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          textTheme: GoogleFonts.poppinsTextTheme(),
          cardTheme: CardThemeData(
            elevation: 0,
            color: colorScheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        home: const HomeView(),
      ),
    );
  }
}
