// lib/widgets/tabs/services_tab.dart

import 'package:flutter/material.dart';
import '../common/app_header.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class ServicesTab extends StatelessWidget {
  final VoidCallback? onBackPressed;
  final VoidCallback? onSettingsPressed;
  
  const ServicesTab({super.key, this.onBackPressed, this.onSettingsPressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header с кнопкой назад
          AppHeader(
            showBackButton: true,
            onBackPressed: onBackPressed,
            onSettingsPressed: onSettingsPressed,
          ),
          
          // Контент
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Услуги',
                    style: AppTextStyles.ralewaySemiBold24.copyWith(
                      color: AppColors.uiBlack,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Кнопки услуг
                  _buildServiceButton(
                    context,
                    icon: Icons.directions_car,
                    title: 'Автосалон',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.cleaning_services,
                    title: 'Детейлинг',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.local_car_wash,
                    title: 'Автомойка',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.build_circle,
                    title: 'Автосервис',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.car_repair,
                    title: 'Кузовной ремонт',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.shield,
                    title: 'Страхование автомобиля',
                    isActive: false,
                  ),
                  const SizedBox(height: 16),
                  
                  _buildServiceButton(
                    context,
                    icon: Icons.payments,
                    title: 'Выкуп вашего авто',
                    isActive: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isActive,
  }) {
    return Container(
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        color: isActive ? AppColors.white : AppColors.backgroundGray,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.uiOrange : Colors.grey[300]!,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isActive
              ? () {
                  // Здесь будет навигация на экран услуги
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Открыть $title'),
                      backgroundColor: AppColors.uiOrange,
                    ),
                  );
                }
              : () {
                  // Показываем что услуга недоступна
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Данная услуга будет доступна в следующих обновлениях'),
                      backgroundColor: AppColors.uiDarkGray,
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isActive 
                        ? AppColors.uiOrange.withOpacity(0.1) 
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isActive ? AppColors.uiOrange : Colors.grey[400],
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.ralewaySemiBold18.copyWith(
                      color: isActive ? AppColors.uiBlack : Colors.grey[500],
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isActive ? AppColors.uiOrange : Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}