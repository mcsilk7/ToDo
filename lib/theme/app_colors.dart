import 'package:flutter/material.dart';

class AppColors {
  // Nowa paleta kolorów
  static const Color primary = Color(0xFF0B78B3);    // Niebieski - główny
  static const Color accent = Color(0xFFD73220);     // Czerwony - akcenty
  static const Color secondary = Color(0xFF1F0062);  // Granatowo-fioletowy - nagłówki
  static const Color brown = Color(0xFF68150A);      // Ciemna czerwień - drugorzędne
  static const Color dark = Color(0xFF1F0062);       // Granatowo-fioletowy - tekst
  
  static const Color background = Color(0xFFF9ECE5); // Kremowy - tło
  static const Color cardBg = Colors.white;
  
  // Gradient główny - niebieski do granatu
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B78B3), Color(0xFF1F0062)],
  );
  
  // Gradient akcentowy - czerwień do ciemnej czerwieni
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD73220), Color(0xFF68150A)],
  );
}