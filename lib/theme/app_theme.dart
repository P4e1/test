import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// Конфигурация темы приложения
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.uiOrange,
        secondary: AppColors.uiBlack,
        surface: AppColors.backgroundGray,
        error: AppColors.uiOrange,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.uiBlack,
        onError: AppColors.white,
      ),
      
      scaffoldBackgroundColor: AppColors.backgroundGray,
      
      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.uiBlack,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: AppTextStyles.hintText,
        errorStyle: AppTextStyles.errorText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.uiOrange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.uiOrange, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.uiOrange, width: 2),
        ),
      ),
      
      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.uiOrange,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.uiOrange.withValues(alpha: 0.6),
          disabledForegroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          textStyle: AppTextStyles.buttonText,
        ),
      ),
      
      // Card theme
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        margin: EdgeInsets.symmetric(vertical: 8),
      ),
      
      // Bottom navigation bar theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.uiOrange,
        unselectedItemColor: AppColors.uiGray,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Checkbox theme
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.uiOrange;
          }
          return AppColors.uiGray;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      
      // Text theme
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.ralewaySemiBold32,
        displayMedium: AppTextStyles.ralewaySemiBold28,
        displaySmall: AppTextStyles.ralewaySemiBold24,
        headlineMedium: AppTextStyles.ralewaySemiBold18,
        bodyLarge: AppTextStyles.manropeMedium16Black,
        bodyMedium: AppTextStyles.manropeMedium16,
        bodySmall: AppTextStyles.manropeMedium14,
        labelLarge: AppTextStyles.buttonText,
      ),
    );
  }
}
