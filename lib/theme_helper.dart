import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppColors {
  static const Color primary = Color(0xFF0F5132); // Deep forest green
  static const Color primaryDark = Color(0xFF0A3622); // Darker forest green
  static const Color primaryLight = Color(0xFF198754); // Lively green
  static const Color accent = Color(0xFF2E7D32); // Vibrant green
  static const Color accentLight = Color(0xFFD1E7DD); // Soft mint background
  static const Color textOnAccent = Color(0xFF0F5132); // Dark green text for mint background
  
  static const Color background = Color(0xFFF4F6F4); // Warm light gray
  static const Color cardBg = Colors.white;
  
  static const Color textPrimary = Color(0xFF212529); // Dark charcoal
  static const Color textSecondary = Color(0xFF6C757D); // Cool gray
  
  static const Color statusWaitingBg = Color(0xFFFFF3CD); // Soft amber
  static const Color statusWaitingText = Color(0xFF664D03); // Dark amber
  
  static const Color statusProcessingBg = Color(0xFFCFF4FC); // Soft blue/cyan
  static const Color statusProcessingText = Color(0xFF055160); // Dark blue/cyan
  
  static const Color statusDoneBg = Color(0xFFD1E7DD); // Soft green
  static const Color statusDoneText = Color(0xFF0F5132); // Dark green

  static const LinearGradient greenGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      spreadRadius: 0,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];
  
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0C000000),
      spreadRadius: 0,
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

class AppStyles {
  static InputDecoration inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      prefixIcon: prefixIcon != null ? IconTheme(
        data: const IconThemeData(color: AppColors.primaryLight),
        child: prefixIcon,
      ) : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  static String formatDate(dynamic timestamp) {
    if (timestamp == null) return "-";
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      final months = [
        "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", 
        "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
      ];
      return "${date.day} ${months[date.month - 1]} ${date.year}";
    }
    return timestamp.toString();
  }
}
