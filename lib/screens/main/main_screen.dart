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
  int _currentIndex = 4; // Начинаем с профиля (как в Android)

  // Список вкладок теперь создается в методе
  List<Widget> _buildTabs() {
    return [
      const HomeTab(),
      const SalonTab(),
      const ServicesTab(),
      const SupportTab(),
      ProfileTab(
        onNavigateToSupport: () {
          setState(() {
            _currentIndex = 3; // ✅ Индекс вкладки Support
          });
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