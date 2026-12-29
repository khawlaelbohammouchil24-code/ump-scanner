import 'package:material_ui/material_ui.dart';

const navy = Color(0xFF1B2C49);
const orange = Color(0xFFFF7900);
const peach = Color(0xFFFFB991);
const palePeach = Color(0xFFFFF0E6);
const ink = Color(0xFF132B49);
ThemeData get umpTheme => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(seedColor: navy)
      .copyWith(primary: navy, secondary: orange, surface: Colors.white),
  fontFamily: 'Roboto',
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.92),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xFFE7E9EC)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xFFE7E9EC)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: orange, width: 1.5),
    ),
  ),
);
