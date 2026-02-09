
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/cars_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../data/models/car_model.dart';
import '../../data/requests/create_car_request.dart';

/// Вкладка "Профиль" с встроенным функционалом автомобилей
class ProfileTab extends StatefulWidget {
  final VoidCallback? onNavigateToSupport;
  
  const ProfileTab({
    super.key,
    this.onNavigateToSupport,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  // Состояния view
  ProfileView _currentView = ProfileView.menu;
  Car? _selectedCar; // Для редактирования
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.loadUserProfile();
    });
  }

  void _navigateToView(ProfileView view, {Car? car}) {
    setState(() {
      _currentView = view;
      _selectedCar = car;
    });
  }

  void _navigateBack() {
    setState(() {
      if (_currentView == ProfileView.carForm) {
        _currentView = ProfileView.carsList;
        _selectedCar = null;
      } else if (_currentView == ProfileView.carsList) {
        _currentView = ProfileView.menu;
      } else if (_currentView == ProfileView.settings) {
        _currentView = ProfileView.menu;
      } else if (_currentView == ProfileView.personalData) {
        _currentView = ProfileView.settings;
      } else if (_currentView == ProfileView.notifications) {
        _currentView = ProfileView.settings;
      } else if (_currentView == ProfileView.documentsList) {
        _currentView = ProfileView.menu;
      } else if (_currentView == ProfileView.documentForm) {
        _currentView = ProfileView.documentsList;
      } else if (_currentView == ProfileView.mapView) {
        _currentView = ProfileView.menu;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundGray,
          body: Column(
            children: [
              _buildHeader(userProvider),
              Expanded(
                child: _buildCurrentView(userProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(UserProvider userProvider) {
    return Container(
      height: 220,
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
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: _currentView != ProfileView.menu 
                        ? _navigateBack 
                        : null,
                  ),
                  const Spacer(),
                  const Text(
                    'LUX AUTO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white),
                    onPressed: () => _navigateToView(ProfileView.settings),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white),
                    onPressed: () => _showNotificationsDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.white,
                    child: Icon(Icons.person, size: 32, color: AppColors.uiBlack),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Личный кабинет',
                          style: TextStyle(color: AppColors.uiGray, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userProvider.user?.fullName ?? 'Загрузка...',
                          style: AppTextStyles.ralewaySemiBold28.copyWith(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentView(UserProvider userProvider) {
    if (userProvider.isLoading && userProvider.user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (userProvider.error != null && userProvider.user == null) {
      return _buildError(userProvider);
    }

    switch (_currentView) {
      case ProfileView.menu:
        return _buildMenuView();
      case ProfileView.carsList:
        return _buildCarsListView();
      case ProfileView.carForm:
        return _buildCarFormView();
      case ProfileView.settings:
        return _buildSettingsView();
      case ProfileView.personalData:
        return _buildPersonalDataView();
      case ProfileView.notifications:
        return _buildNotificationsView();
      case ProfileView.documentsList:
        return _buildDocumentsListView();
      case ProfileView.documentForm:
        return _buildDocumentFormView();
      case ProfileView.mapView:
        return _buildMapView();
    }
  }

  // ============ МЕНЮ ПРОФИЛЯ ============
  Widget _buildMenuView() {
    return RefreshIndicator(
      onRefresh: () {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        return userProvider.loadUserProfile(forceRefresh: true);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Личный кабинет',
              style: AppTextStyles.ralewaySemiBold24.copyWith(
                color: AppColors.uiBlack,
              ),
            ),
            const SizedBox(height: 16),
            _buildMenu(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildMenuItem(Icons.folder, 'Мои обращения\nи записи', onTap: () {}),
          _buildDivider(),
          _buildMenuItem(
            Icons.directions_car,
            'Мои автомобили',
            onTap: () {
              final carsProvider = Provider.of<CarsProvider>(context, listen: false);
              carsProvider.loadCars();
              _navigateToView(ProfileView.carsList);
            },
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.description,
            'Мои документы',
            onTap: () => _navigateToView(ProfileView.documentsList),
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.support_agent,
            'Чат с поддержкой',
            onTap: widget.onNavigateToSupport,
          ),
          _buildDivider(),
          _buildMenuItem(
            Icons.map,
            'Карта проезда',
            onTap: () => _navigateToView(ProfileView.mapView),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(icon, color: AppColors.uiDarkGray),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: AppTextStyles.ralewaySemiBold18),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 10, color: AppColors.backgroundGray);
  }

  // ============ СПИСОК АВТОМОБИЛЕЙ ============
  Widget _buildCarsListView() {
    return Consumer<CarsProvider>(
      builder: (context, carsProvider, child) {
        if (carsProvider.isLoading && !carsProvider.hasCars) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => carsProvider.loadCars(forceRefresh: true),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Мои автомобили',
                  style: AppTextStyles.ralewaySemiBold24.copyWith(
                    color: AppColors.uiBlack,
                  ),
                ),
                const SizedBox(height: 16),
                
                if (carsProvider.hasCars)
                  ...carsProvider.cars.map((car) => _buildCarCard(car)),
                
                if (!carsProvider.hasCars) _buildEmptyState(),
                
                const SizedBox(height: 16),
                _buildAddCarButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarCard(Car car) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _navigateToView(ProfileView.carForm, car: car),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.backgroundGray,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _buildPhotoPlaceholder(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${car.brand} ${car.model}',
                      style: AppTextStyles.ralewaySemiBold18,
                    ),
                    const SizedBox(height: 4),
                    if (car.vin != null)
                      Text(
                        'VIN: ${car.vin}',
                        style: AppTextStyles.manropeMedium14.copyWith(
                          color: AppColors.uiDarkGray,
                        ),
                      ),
                    Text(
                      'ГРЗ: ${car.licensePlate}',
                      style: AppTextStyles.manropeMedium14.copyWith(
                        color: AppColors.uiDarkGray,
                      ),
                    ),
                    Text(
                      'без фото',
                      style: AppTextStyles.manropeMedium14.copyWith(
                        color: AppColors.uiOrange,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Кнопка удаления
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 28),
                    onPressed: () => _showDeleteConfirmation(car),
                    tooltip: 'Удалить автомобиль',
                  ),
                  const SizedBox(height: 8),
                  Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car, size: 40, color: Colors.grey[400]),
          const SizedBox(height: 4),
          Text('Без фото', style: TextStyle(fontSize: 10, color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'У вас пока нет автомобилей',
              style: AppTextStyles.manropeMedium16.copyWith(color: AppColors.uiDarkGray),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddCarButton() {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton.icon(
        onPressed: () => _navigateToView(ProfileView.carForm),
        icon: const Icon(Icons.add, size: 28),
        label: const Text('ДОБАВИТЬ АВТОМОБИЛЬ', style: AppTextStyles.buttonText),
      ),
    );
  }

  // ============ ФОРМА АВТОМОБИЛЯ ============
  Widget _buildCarFormView() {
    return _CarForm(
      car: _selectedCar,
      onSaved: () {
        final carsProvider = Provider.of<CarsProvider>(context, listen: false);
        carsProvider.loadCars(forceRefresh: true);
        _navigateToView(ProfileView.carsList);
      },
    );
  }

  // ============ НАСТРОЙКИ ============
  Widget _buildSettingsView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Настройки',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Кнопки меню настроек
          _buildSettingsMenu(),
          
          const SizedBox(height: 32),
          
          // Кнопка выхода
          _buildLogoutButton(),
          
          const SizedBox(height: 16),
          
          // Кнопка удаления аккаунта
          _buildDeleteAccountButton(),
        ],
      ),
    );
  }

  Widget _buildSettingsMenu() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildSettingsMenuItem(
            Icons.person_outline,
            'Личные данные',
            onTap: () => _navigateToView(ProfileView.personalData),
          ),
          _buildDivider(),
          _buildSettingsMenuItem(
            Icons.notifications_outlined,
            'Настройки уведомлений',
            onTap: () => _navigateToView(ProfileView.notifications),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(icon, color: AppColors.uiDarkGray),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: AppTextStyles.ralewaySemiBold18),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton(
        onPressed: () async {
          // Показываем диалог подтверждения
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Выход из аккаунта'),
              content: const Text('Вы уверены, что хотите выйти?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Отмена'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Выйти', style: TextStyle(color: AppColors.uiOrange)),
                ),
              ],
            ),
          );

          if (confirmed == true && mounted) {
            // Выходим из аккаунта
            final userProvider = Provider.of<UserProvider>(context, listen: false);
            final carsProvider = Provider.of<CarsProvider>(context, listen: false);
            
            await userProvider.logout();
            carsProvider.clearCars();
            
            // Навигация на экран авторизации с полной очисткой стека навигации
            if (mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/auth',
                (route) => false,
              );
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.uiBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          'ВЫХОД ИЗ АККАУНТА',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteAccountButton() {
    return Center(
      child: TextButton(
        onPressed: () async {
          // Показываем диалог подтверждения
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Удаление аккаунта'),
              content: const Text(
                'Вы уверены, что хотите удалить аккаунт? '
                'Это действие необратимо и все ваши данные будут удалены.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Отмена'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );

          if (confirmed == true && mounted) {
            // TODO: Реализовать удаление аккаунта через API
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Функция удаления аккаунта будет доступна позже'),
                backgroundColor: AppColors.uiOrange,
              ),
            );
          }
        },
        child: const Text(
          'Удалить аккаунт',
          style: TextStyle(
            color: AppColors.uiOrange,
            fontSize: 14,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  // ============ ЛИЧНЫЕ ДАННЫЕ ============
  Widget _buildPersonalDataView() {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Личные данные',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Основные данные (неизменяемые)
          _buildReadOnlyField('Имя', user?.firstName ?? ''),
          const SizedBox(height: 16),
          _buildReadOnlyField('Фамилия', user?.lastName ?? ''),
          const SizedBox(height: 16),
          _buildReadOnlyField('Отчество', user?.middleName ?? ''),
          const SizedBox(height: 16),
          _buildReadOnlyField('Дата рождения', user?.birthDate ?? ''),
          
          const SizedBox(height: 32),
          
          // Заголовок контактной информации
          Text(
            'Контактная информация',
            style: AppTextStyles.ralewaySemiBold18.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 16),
          
          // Редактируемые поля
          _buildEditableField(
            'E-mail',
            user?.email ?? '',
            onTap: () => _showEditEmailDialog(context, user?.email ?? ''),
          ),
          const SizedBox(height: 16),
          
          // Телефон - только для чтения (без кнопки "Изменить")
          _buildReadOnlyField('Номер телефона', user?.phone ?? ''),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.manropeMedium14.copyWith(
              color: AppColors.uiDarkGray,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.isNotEmpty ? value : 'Не указано',
            style: AppTextStyles.manropeMedium16.copyWith(
              color: value.isNotEmpty ? AppColors.uiBlack : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField(String label, String value, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.manropeMedium14.copyWith(
                      color: AppColors.uiDarkGray,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value.isNotEmpty ? value : 'Не указано',
                    style: AppTextStyles.manropeMedium16.copyWith(
                      color: value.isNotEmpty ? AppColors.uiBlack : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Изменить',
              style: AppTextStyles.manropeMedium14.copyWith(
                color: AppColors.uiOrange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ НАСТРОЙКИ УВЕДОМЛЕНИЙ ============
  Widget _buildNotificationsView() {
    return const _NotificationsSettings();
  }

  // ============ ДОКУМЕНТЫ ============
  
  Widget _buildDocumentsListView() {
    // Заглушка: тестовые документы
    final List<Map<String, dynamic>> mockDocuments = [
      {
        'id': 1,
        'title': 'Свидетельство о регистрации',
        'data': {'Серия': '77 АА', 'Номер': '123456'}
      },
      {
        'id': 2,
        'title': 'Полис ОСАГО',
        'data': {'Серия': 'ХХХ', 'Номер': '1234567890'}
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Мои документы',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Список документов
          if (mockDocuments.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.description_outlined, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Нет документов',
                      style: AppTextStyles.ralewaySemiBold18.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            ...mockDocuments.map((doc) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildDocumentCard(
                doc['title'],
                doc['data'],
                onDelete: () {
                  // Заглушка удаления
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Функция удаления будет доступна позже'),
                      backgroundColor: AppColors.uiOrange,
                    ),
                  );
                },
              ),
            )),
          
          const SizedBox(height: 16),
          
          // Кнопка добавить
          SizedBox(
            width: double.infinity,
            height: 72,
            child: ElevatedButton.icon(
              onPressed: () => _navigateToView(ProfileView.documentForm),
              icon: const Icon(Icons.add, size: 28),
              label: const Text('ДОБАВИТЬ ДОКУМЕНТ', style: AppTextStyles.buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.uiBlack,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(String title, Map<String, String> data, {VoidCallback? onDelete}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.ralewaySemiBold18.copyWith(
                    color: AppColors.uiBlack,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.uiOrange),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...data.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Text(
                  '${entry.key}: ',
                  style: AppTextStyles.manropeMedium14.copyWith(
                    color: AppColors.uiDarkGray,
                  ),
                ),
                Text(
                  entry.value,
                  style: AppTextStyles.manropeMedium16.copyWith(
                    color: AppColors.uiBlack,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDocumentFormView() {
    return const _DocumentForm();
  }

  // ============ КАРТА ПРОЕЗДА ============
  
  Widget _buildMapView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Мы на карте',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Контейнер под карту
          Container(
            width: double.infinity,
            height: 400,
            decoration: BoxDecoration(
              color: AppColors.backgroundGray,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Карта загружается...',
                  style: AppTextStyles.ralewaySemiBold18.copyWith(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Интеграция с картами будет доступна позже',
                  style: AppTextStyles.manropeMedium14.copyWith(
                    color: AppColors.uiDarkGray,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Адрес
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: AppColors.uiOrange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Наш адрес',
                        style: AppTextStyles.ralewaySemiBold18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'г. Москва, ул. Примерная, д. 123',
                  style: AppTextStyles.manropeMedium16.copyWith(
                    color: AppColors.uiDarkGray,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.access_time, color: AppColors.uiOrange),
                    const SizedBox(width: 12),
                    Text(
                      'Пн-Вс: 09:00 - 21:00',
                      style: AppTextStyles.manropeMedium16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============ ДИАЛОГИ РЕДАКТИРОВАНИЯ ============
  
  /// Диалог редактирования email
  Future<void> _showEditEmailDialog(BuildContext context, String currentEmail) async {
    final TextEditingController emailController = TextEditingController(text: currentEmail);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Изменить E-mail'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              hintText: 'example@mail.com',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Введите email';
              }
              // Простая валидация email
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Введите корректный email';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, emailController.text.trim());
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result != null && result != currentEmail && mounted) {
      // Сохраняем изменения
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final success = await userProvider.updateUserData(email: result);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email успешно обновлён'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userProvider.error ?? 'Ошибка обновления'),
              backgroundColor: AppColors.uiOrange,
            ),
          );
        }
      }
    }

    emailController.dispose();
  }

  /// Диалог редактирования телефона
  Future<void> _showEditPhoneDialog(BuildContext context, String currentPhone) async {
    final TextEditingController phoneController = TextEditingController(
      text: currentPhone.startsWith('7') ? '+$currentPhone' : currentPhone,
    );
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Изменить номер телефона'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Номер телефона',
              hintText: '+79001234567',
              border: OutlineInputBorder(),
              prefixText: '+',
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Введите номер телефона';
              }
              // Убираем + если есть
              final phone = value.replaceAll('+', '');
              if (phone.length != 11) {
                return 'Номер должен содержать 11 цифр';
              }
              if (!phone.startsWith('7')) {
                return 'Номер должен начинаться с +7';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                // Убираем + и отправляем только цифры
                final phone = phoneController.text.trim().replaceAll('+', '');
                Navigator.pop(context, phone);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result != null && result != currentPhone && mounted) {
      // Сохраняем изменения
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final success = await userProvider.updateUserData(phone: result);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Номер телефона успешно обновлён'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userProvider.error ?? 'Ошибка обновления'),
              backgroundColor: AppColors.uiOrange,
            ),
          );
        }
      }
    }

    phoneController.dispose();
  }

  /// Диалог уведомлений (заглушка)
  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.notifications_off_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Нет уведомлений',
                style: AppTextStyles.ralewaySemiBold24.copyWith(
                  color: AppColors.uiBlack,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'У вас пока нет новых уведомлений',
                style: AppTextStyles.manropeMedium14.copyWith(
                  color: AppColors.uiDarkGray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ЗАКРЫТЬ', style: AppTextStyles.buttonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============ УДАЛЕНИЕ АВТОМОБИЛЯ ============
  Future<void> _showDeleteConfirmation(Car car) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удалить автомобиль?'),
        content: Text(
          'Вы уверены, что хотите удалить ${car.brand} ${car.model} (${car.licensePlate})?',
          style: AppTextStyles.manropeMedium16,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ОТМЕНА', style: TextStyle(color: AppColors.uiDarkGray)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('УДАЛИТЬ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteCar(car);
    }
  }

  Future<void> _deleteCar(Car car) async {
    final carsProvider = Provider.of<CarsProvider>(context, listen: false);
    
    // Показываем индикатор загрузки
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    final success = await carsProvider.deleteCar(car.id);

    if (!mounted) return;
    Navigator.of(context).pop(); // Закрываем индикатор

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${car.brand} ${car.model} удален'),
          backgroundColor: Colors.green,
        ),
      );
      // Список автоматически обновится через Consumer
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(carsProvider.error ?? 'Ошибка удаления'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildError(UserProvider userProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.uiOrange),
          const SizedBox(height: 16),
          Text(userProvider.error ?? 'Ошибка', style: AppTextStyles.manropeMedium16),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => userProvider.loadUserProfile(forceRefresh: true),
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }
}

// ============ ENUM ДЛЯ СОСТОЯНИЙ ============
enum ProfileView {
  menu,              // Главное меню профиля
  carsList,          // Список автомобилей
  carForm,           // Форма добавления/редактирования
  settings,          // Настройки
  personalData,      // Личные данные
  notifications,     // Настройки уведомлений
  documentsList,     // Список документов
  documentForm,      // Форма добавления документа
  mapView,           // Карта проезда
}

// ============ ФОРМА АВТОМОБИЛЯ (ВИДЖЕТ) ============
class _CarForm extends StatefulWidget {
  final Car? car;
  final VoidCallback onSaved;

  const _CarForm({this.car, required this.onSaved});

  @override
  State<_CarForm> createState() => _CarFormState();
}

class _CarFormState extends State<_CarForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _licensePlateController;
  late TextEditingController _vinCodeController;
  late TextEditingController _mileageController;
  
  String? _selectedBrand;
  String? _selectedModel;
  int? _selectedYear;
  String? _selectedEngine;
  bool _isLoading = false;

  final List<String> _brands = [
    'Toyota', 'Mercedes-Benz', 'BMW', 'Audi', 'Volkswagen',
    'Hyundai', 'Kia', 'Nissan', 'Honda', 'Mazda',
    'Lada', 'UAZ', 'Renault', 'Skoda', 'Volvo',
    'Ford', 'Chevrolet', 'Mitsubishi', 'Subaru', 'Lexus',
    'Другое'
  ];
  
  final List<String> _models = [
    // Toyota
    'Camry', 'Corolla', 'RAV4', 'Land Cruiser', 'Highlander',
    // Mercedes
    'E-Class', 'S-Class', 'GLE', 'GLC', 'C-Class',
    // BMW
    '3 Series', '5 Series', 'X5', 'X3', 'X1',
    // Audi
    'A4', 'A6', 'Q5', 'Q7', 'Q3',
    // VW
    'Polo', 'Tiguan', 'Passat', 'Golf',
    // Hyundai
    'Solaris', 'Creta', 'Tucson', 'Santa Fe',
    // Kia
    'Rio', 'Sportage', 'Sorento', 'Cerato',
    // Skoda
    'Octavia', 'Rapid', 'Kodiaq', 'Superb',
    // Другие
    'Другое'
  ];
  
  final List<String> _engines = [
    '1.6 MT', '1.6 AT', '2.0 MT', '2.0 AT',
    '2.5 AT', '3.0 AT', '3.5 AT',
    'Diesel 2.0', 'Diesel 2.5', 'Diesel 3.0',
    'Hybrid 2.0', 'Electric'
  ];

  @override
  void initState() {
    super.initState();
    _licensePlateController = TextEditingController(text: widget.car?.licensePlate ?? '');
    _vinCodeController = TextEditingController(text: widget.car?.vin ?? '');
    _mileageController = TextEditingController(
      text: widget.car?.mileage?.toString() ?? '',
    );
    
    _selectedBrand = widget.car?.brand;
    _selectedModel = widget.car?.model;
    _selectedYear = widget.car?.year;
    _selectedEngine = widget.car?.engine;
  }

  @override
  void dispose() {
    _licensePlateController.dispose();
    _vinCodeController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.car != null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedBrand == null || _selectedModel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите марку и модель'),
          backgroundColor: AppColors.uiOrange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final carsProvider = Provider.of<CarsProvider>(context, listen: false);
    final request = CreateCarRequest(
      brand: _selectedBrand!,
      model: _selectedModel!,
      licensePlate: _licensePlateController.text.trim(),
      vin: _vinCodeController.text.trim().isNotEmpty 
          ? _vinCodeController.text.trim() 
          : null,
      year: _selectedYear,
      engine: _selectedEngine,
      mileage: _mileageController.text.isNotEmpty 
          ? int.tryParse(_mileageController.text) 
          : null,
    );

    bool success;
    if (_isEditing) {
      success = await carsProvider.updateCar(widget.car!.id, request);
    } else {
      success = await carsProvider.createCar(request);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Изменения сохранены' : 'Автомобиль добавлен'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onSaved();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(carsProvider.error ?? 'Ошибка'),
          backgroundColor: AppColors.uiOrange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Редактирование автомобиля' : 'Добавить автомобиль',
              style: AppTextStyles.ralewaySemiBold24,
            ),
            const SizedBox(height: 24),
            
            _buildPhotoSection(),
            const SizedBox(height: 24),
            
            Text('Основная информация', style: AppTextStyles.ralewaySemiBold18),
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _licensePlateController,
              label: 'Гос. номер',
              validator: (v) => v!.isEmpty ? 'Введите гос. номер' : null,
            ),
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _vinCodeController,
              label: 'VIN-код (опционально)',
              maxLength: 17,
            ),
            const SizedBox(height: 24),
            
            Text('Дополнительные данные', style: AppTextStyles.ralewaySemiBold18),
            const SizedBox(height: 16),
            
            _buildDropdown('Марка', _selectedBrand, _brands, (v) => setState(() => _selectedBrand = v)),
            const SizedBox(height: 16),
            _buildDropdown('Модель', _selectedModel, _models, (v) => setState(() => _selectedModel = v)),
            const SizedBox(height: 16),
            _buildYearDropdown(),
            const SizedBox(height: 16),
            _buildDropdown('Двигатель (опционально)', _selectedEngine, _engines, (v) => setState(() => _selectedEngine = v)),
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _mileageController,
              label: 'Пробег (км, опционально)',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),
            
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          _buildUploadButton(),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return ElevatedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Функция загрузки фото будет доступна позже')),
        );
      },
      icon: const Icon(Icons.camera_alt, size: 20),
      label: const Text('Загрузить фото'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.uiOrange,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        counterText: '',
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    // ✅ БЕЗОПАСНАЯ ПРОВЕРКА: динамически добавляем текущее значение
    final allItems = List<String>.from(items);
    if (value != null && !allItems.contains(value)) {
      allItems.insert(0, value); // Добавляем в начало списка
    }
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
        ),
        items: allItems.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        isExpanded: true,
      ),
    );
  }

  Widget _buildYearDropdown() {
    final years = List.generate(50, (i) => DateTime.now().year - i);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonFormField<int>(
        initialValue: _selectedYear,
        decoration: const InputDecoration(labelText: 'Год (опционально)', border: InputBorder.none),
        items: years.map((year) => DropdownMenuItem(value: year, child: Text('$year'))).toList(),
        onChanged: (v) => setState(() => _selectedYear = v),
        isExpanded: true,
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _save,
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(_isEditing ? 'СОХРАНИТЬ' : 'ДОБАВИТЬ', style: AppTextStyles.buttonText),
      ),
    );
  }
}

// ============ ВИДЖЕТ НАСТРОЕК УВЕДОМЛЕНИЙ ============
class _NotificationsSettings extends StatefulWidget {
  const _NotificationsSettings();

  @override
  State<_NotificationsSettings> createState() => _NotificationsSettingsState();
}

class _NotificationsSettingsState extends State<_NotificationsSettings> {
  // Состояния переключателей
  bool _upcomingEvents = true;
  bool _settingsNotifications = false;
  bool _priceChanges = true;
  bool _newsletters = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Настройки уведомлений',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Предстоящее событие
          _buildNotificationToggle(
            'Предстоящее событие',
            _upcomingEvents,
            (value) => setState(() => _upcomingEvents = value),
          ),
          const SizedBox(height: 16),
          
          // Настройки уведомлений
          _buildNotificationToggle(
            'Настройки уведомлений',
            _settingsNotifications,
            (value) => setState(() => _settingsNotifications = value),
          ),
          const SizedBox(height: 16),
          
          // Изменение цен
          _buildNotificationToggle(
            'Изменение цен',
            _priceChanges,
            (value) => setState(() => _priceChanges = value),
          ),
          const SizedBox(height: 16),
          
          // Рассылки
          _buildNotificationToggle(
            'Рассылки',
            _newsletters,
            (value) => setState(() => _newsletters = value),
          ),
          
          const SizedBox(height: 32),
          
          // Кнопка сохранения
          SizedBox(
            width: double.infinity,
            height: 72,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Сохранить настройки через API
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Настройки сохранены'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('СОХРАНИТЬ', style: AppTextStyles.buttonText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.ralewaySemiBold18.copyWith(
                color: AppColors.uiBlack,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.uiOrange,
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey[300],
          ),
        ],
      ),
    );
  }
}

// ============ ВИДЖЕТ ФОРМЫ ДОКУМЕНТА ============
class _DocumentForm extends StatefulWidget {
  const _DocumentForm();

  @override
  State<_DocumentForm> createState() => _DocumentFormState();
}

class _DocumentFormState extends State<_DocumentForm> {
  String? _selectedType;
  final Map<String, TextEditingController> _controllers = {};

  final Map<String, List<String>> _documentFields = {
    'Свидетельство о регистрации': ['Серия', 'Номер'],
    'Паспорт нового владельца': ['Серия', 'Номер', 'Кем выдан', 'Дата выдачи'],
    'Документ о праве собственности': ['Номер документа', 'Дата выдачи'],
    'Полис ОСАГО': ['Серия', 'Номер', 'Срок действия'],
  };

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateControllers() {
    // Очищаем старые контроллеры
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();

    // Создаём новые для выбранного типа
    if (_selectedType != null) {
      final fields = _documentFields[_selectedType!] ?? [];
      for (var field in fields) {
        final controller = TextEditingController();
        controller.addListener(() => setState(() {})); // Обновляем состояние при вводе
        _controllers[field] = controller;
      }
    }
  }

  bool _areAllFieldsFilled() {
    if (_controllers.isEmpty) return false;
    
    for (var controller in _controllers.values) {
      if (controller.text.trim().isEmpty) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Добавить документ',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 24),
          
          // Выбор типа документа
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Тип документа',
                border: InputBorder.none,
              ),
              items: _documentFields.keys.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value;
                  _updateControllers();
                });
              },
              isExpanded: true,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Поля для выбранного типа документа
          if (_selectedType != null) ...[
            Text(
              'Данные документа',
              style: AppTextStyles.ralewaySemiBold18.copyWith(
                color: AppColors.uiBlack,
              ),
            ),
            const SizedBox(height: 16),
            
            ...(_documentFields[_selectedType!] ?? []).map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _controllers[field],
                    decoration: InputDecoration(
                      labelText: field,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              );
            }),
            
            const SizedBox(height: 24),
            
            // Кнопка сохранить
            SizedBox(
              width: double.infinity,
              height: 72,
              child: ElevatedButton(
                onPressed: _selectedType == null || !_areAllFieldsFilled()
                    ? null  // Неактивна если тип не выбран или поля не заполнены
                    : () {
                        // Заглушка сохранения
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Документ сохранён (заглушка)'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pop(context);
                      },
                child: const Text('СОХРАНИТЬ', style: AppTextStyles.buttonText),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
