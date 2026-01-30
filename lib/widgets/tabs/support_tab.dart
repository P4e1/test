import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Вкладка "Поддержка" - аналог SupportFragment.kt
class SupportTab extends StatelessWidget {
  const SupportTab({super.key});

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
                Icons.support_agent,
                size: 80,
                color: AppColors.uiOrange,
              ),
              SizedBox(height: 16),
              Text(
                'Поддержка',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.uiBlack,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Раздел находится в разработке.\nМы сообщим, когда он станет доступен!',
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
