import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/user_provider.dart'; 

/// Вкладка "Главная" - аналог HomeFragment.kt
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundGray,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Приветствие
                  Text(
                    'Добро пожаловать!',
                    style: AppTextStyles.ralewaySemiBold24.copyWith(
                      fontSize: 24,
                      color: AppColors.uiBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userProvider.user?.firstName ?? 'Пользователь',
                    style: AppTextStyles.ralewaySemiBold18.copyWith(
                      color: AppColors.uiOrange,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Быстрые действия
                  const Text(
                    'Быстрые действия',
                    style: AppTextStyles.ralewaySemiBold18,
                  ),
                  const SizedBox(height: 16),
                  // Первый ряд карточек
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAction(
                          icon: Icons.build,
                          title: 'Записаться на сервис',
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          icon: Icons.directions_car,
                          title: 'Каталог автомобилей',
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Вторая карточка
                  _buildQuickActionWide(
                    icon: Icons.track_changes,
                    title: 'Отследить заказ',
                    onTap: () {},
                  ),
                  const SizedBox(height: 32),
                  // Последние заказы
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Последние заказы',
                        style: AppTextStyles.ralewaySemiBold18,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'Смотреть все',
                          style: AppTextStyles.manropeMedium14.copyWith(
                            color: AppColors.uiOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildEmptyOrders(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: AppColors.uiOrange,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.uiBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionWide({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 80,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 48,
                color: AppColors.uiOrange,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.uiBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(16),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car,
              size: 32,
              color: AppColors.uiDarkGray,
            ),
            SizedBox(height: 8),
            Text(
              'У вас пока нет заказов',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.uiDarkGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}