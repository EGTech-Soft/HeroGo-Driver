import 'package:flutter/material.dart';


Color color = const Color(0xFF2E7D32); // primaryDark

ThemeData light = ThemeData(
  fontFamily: 'Roboto',
   primaryColor: color,                           // #2E7D32
  secondaryHeaderColor: const Color(0xFF4CAF50), 
  disabledColor: const Color(0xFFBDBDBD),
  brightness: Brightness.light,
  hintColor: const Color(0xFF9E9E9E),
  cardColor: Colors.white,
  scaffoldBackgroundColor: const Color(0xFFFFFFFF),
  shadowColor: Colors.black.withOpacity(0.04),

  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFF263238)),  // textDarkGray
    bodyMedium: TextStyle(color: Color(0xFF263238)),
    bodySmall: TextStyle(color: Color(0xFF263238)),
  ),

  iconTheme: IconThemeData(color: color),

  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: color,
    elevation: 0,
    iconTheme: IconThemeData(color: color),
    titleTextStyle: const TextStyle(
      color: Color(0xFF263238),
      fontSize: 18,
      fontFamily: 'Roboto',
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: color),
  ),

  colorScheme: ColorScheme.light(
    primary: color,
    secondary: const Color(0xFF4CAF50),  // primaryMedium
    onPrimary: Colors.white,
    onSurface: const Color(0xFF263238),
  ).copyWith(
    surface: const Color(0xFFFCFCFC),
    error: const Color(0xFFE84D4F),
  ),

  popupMenuTheme: const PopupMenuThemeData(color: Colors.white, surfaceTintColor: Colors.white),
  dialogTheme: const DialogThemeData(surfaceTintColor: Colors.white),

  floatingActionButtonTheme: FloatingActionButtonThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(500)),
    backgroundColor: color,
    foregroundColor: Colors.white,
  ),

  bottomAppBarTheme: const BottomAppBarTheme(
    surfaceTintColor: Colors.white,
    height: 60,
    padding: EdgeInsets.symmetric(vertical: 5),
  ),

  dividerTheme: const DividerThemeData(thickness: 0.2, color: Color(0xFFBDBDBD)),
  tabBarTheme: const TabBarThemeData(dividerColor: Colors.transparent),
);

