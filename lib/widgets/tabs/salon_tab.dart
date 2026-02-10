// lib/widgets/tabs/salon_tab.dart

import 'package:flutter/material.dart';
import '../common/app_header.dart';

class SalonTab extends StatelessWidget {
  final VoidCallback? onBackPressed;
  final VoidCallback? onSettingsPressed;
  
  const SalonTab({super.key, this.onBackPressed, this.onSettingsPressed});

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
                  const Text(
                    'Салон',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Здесь ваш контент страницы салона
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text('Каталог автомобилей'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
