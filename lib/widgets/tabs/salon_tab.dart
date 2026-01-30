import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Вкладка "Салон" - аналог SalonFragment.kt
class SalonTab extends StatelessWidget {
  const SalonTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_car,
                size: 80,
                color: AppColors.uiOrange,
              ),
              SizedBox(height: 16),
              Text(
                'Салон',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.uiBlack,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Здесь будет информация о салоне\nи каталог автомобилей',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.uiDarkGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
