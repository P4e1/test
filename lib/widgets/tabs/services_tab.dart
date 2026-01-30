import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

/// Вкладка "Услуги" - аналог ServicesFragment.kt
class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Наши услуги',
                    style: AppTextStyles.ralewaySemiBold24.copyWith(
                      color: AppColors.uiBlack,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildServicesMenu(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 160,
      decoration: const BoxDecoration(
        color: AppColors.uiBlack,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Услуги',
                style: AppTextStyles.ralewaySemiBold32.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServicesMenu() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildMenuItem(Icons.directions_car, 'Автосалон'),
          _buildDivider(),
          _buildMenuItem(Icons.cleaning_services, 'Детейлинг'),
          _buildDivider(),
          _buildMenuItem(Icons.build, 'Автосервис'),
          _buildDivider(),
          _buildMenuItem(Icons.construction, 'Кузовной ремонт'),
          _buildDivider(),
          _buildMenuItem(Icons.shield, 'Страхование\nавтомобилей'),
          _buildDivider(),
          _buildMenuItem(Icons.attach_money, 'Выкуп вашего авто'),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    return InkWell(
      onTap: () {},
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(icon, color: AppColors.uiDarkGray),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.ralewaySemiBold18,
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 10,
      color: AppColors.backgroundGray,
    );
  }
}
