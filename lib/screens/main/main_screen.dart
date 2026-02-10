// lib/screens/main/main_screen.dart

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/tabs/home_tab.dart';
import '../../widgets/tabs/profile_tab.dart';
import '../../widgets/tabs/services_tab.dart';
import '../../widgets/tabs/salon_tab.dart';
import '../../widgets/tabs/support_tab.dart';

/// Главный экран с навигацией - аналог MainActivity.kt
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; // Начинаем с главной
  
  // Callback для программного открытия настроек ProfileTab
  VoidCallback? _openProfileSettings;

  // Метод для перехода на HomeTab
  void _navigateToHome() {
    setState(() {
      _currentIndex = 0;
    });
  }

  // Метод для перехода в настройки ProfileTab
  void _navigateToProfileSettings() {
    setState(() {
      _currentIndex = 4; // Переключаемся на ProfileTab
    });
    // Открываем настройки программно
    Future.delayed(const Duration(milliseconds: 100), () {
      _openProfileSettings?.call();
    });
  }

  // Список вкладок с callbacks
  List<Widget> _buildTabs() {
    return [
      HomeTab(onSettingsPressed: _navigateToProfileSettings),
      SalonTab(
        onBackPressed: _navigateToHome,
        onSettingsPressed: _navigateToProfileSettings,
      ),
      ServicesTab(
        onBackPressed: _navigateToHome,
        onSettingsPressed: _navigateToProfileSettings,
      ),
      SupportTab(
        onBackPressed: _navigateToHome,
        onSettingsPressed: _navigateToProfileSettings,
      ),
      ProfileTab(
        onNavigateToHome: _navigateToHome,
        onNavigateToSupport: () {
          setState(() {
            _currentIndex = 3; // Индекс SupportTab
          });
        },
        onSettingsOpened: (callback) {
          // Сохраняем callback для программного открытия настроек
          _openProfileSettings = callback;
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _buildTabs();
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.uiOrange,
            unselectedItemColor: AppColors.uiGray,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Главная',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.directions_car),
                label: 'Салон',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.build),
                label: 'Услуги',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.support_agent),
                label: 'Поддержка',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
