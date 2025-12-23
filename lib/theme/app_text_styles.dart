import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Текстовые стили приложения
/// Эмулируют шрифты Raleway и Manrope из Android приложения
class AppTextStyles {
  // Raleway styles (заголовки)
  static const TextStyle ralewaySemiBold24 = TextStyle(
    fontFamily: 'Raleway',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.uiOrange,
  );

  static const TextStyle ralewaySemiBold32 = TextStyle(
    fontFamily: 'Raleway',
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.uiBlack,
  );

  static const TextStyle ralewaySemiBold28 = TextStyle(
    fontFamily: 'Raleway',
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle ralewaySemiBold18 = TextStyle(
    fontFamily: 'Raleway',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.uiBlack,
  );

  // Manrope styles (основной текст)
  static const TextStyle manropeMedium16 = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.uiDarkGray,
  );

  static const TextStyle manropeMedium16Black = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.uiBlack,
  );

  static const TextStyle manropeMedium14 = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.uiGray,
  );

  static const TextStyle manropeBold18 = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.uiWhite,
  );

  // Button styles
  static const TextStyle buttonText = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.uiWhite,
    letterSpacing: 0,
  );

  // Error styles
  static const TextStyle errorText = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.uiOrange,
  );

  // Hint styles
  static const TextStyle hintText = TextStyle(
    fontFamily: 'Manrope',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.uiDarkGray,
  );
}
