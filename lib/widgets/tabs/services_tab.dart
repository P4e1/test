import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../providers/car_wash_provider.dart';
import '../../../providers/cars_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../data/models/car_wash_booking.dart';

/// Вкладка "Услуги" с встроенным функционалом автомойки
class ServicesTab extends StatefulWidget {
  const ServicesTab({super.key});

  @override
  State<ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<ServicesTab> {
  ServiceView _currentView = ServiceView.menu;
  int? _selectedCarId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarsProvider>().loadCars();
    });
  }

  void _navigateToView(ServiceView view) {
    setState(() {
      _currentView = view;
      if (view == ServiceView.menu) {
        _selectedCarId = null;
        context.read<CarWashProvider>().resetSelection();
      } else if (view == ServiceView.carWashList) {
        context.read<CarWashProvider>().loadMyBookings();
      }
    });
  }

  void _navigateBack() {
    setState(() {
      if (_currentView == ServiceView.carWashBooking || 
          _currentView == ServiceView.carWashList) {
        _currentView = ServiceView.menu;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildCurrentView()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
                  if (_currentView != ServiceView.menu)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: _navigateBack,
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
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.white,
                    child: Icon(Icons.build_circle, size: 32, color: AppColors.uiOrange),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Наши услуги',
                          style: TextStyle(color: AppColors.uiGray, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getTitle(),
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

  String _getTitle() {
    switch (_currentView) {
      case ServiceView.menu:
        return 'Услуги';
      case ServiceView.carWashBooking:
        return 'Запись на мойку';
      case ServiceView.carWashList:
        return 'Мои записи';
    }
  }

  Widget _buildCurrentView() {
    switch (_currentView) {
      case ServiceView.menu:
        return _buildMenuView();
      case ServiceView.carWashBooking:
        return _buildCarWashBookingView();
      case ServiceView.carWashList:
        return _buildCarWashListView();
    }
  }

  // ============ ГЛАВНОЕ МЕНЮ ============
  Widget _buildMenuView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Выберите услугу',
            style: AppTextStyles.ralewaySemiBold24.copyWith(
              color: AppColors.uiBlack,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildServiceCard(
            Icons.local_car_wash,
            AppColors.uiBlue,
            'Автомойка',
            'Записаться на мойку',
            onTap: () => _navigateToView(ServiceView.carWashBooking),
          ),
          const SizedBox(height: 12),
          
          _buildServiceCard(
            Icons.list_alt,
            AppColors.uiGreen,
            'Мои записи',
            'История записей на автомойку',
            onTap: () => _navigateToView(ServiceView.carWashList),
          ),
          const SizedBox(height: 12),
          
          _buildServiceCard(
            Icons.build,
            AppColors.uiOrange,
            'Автосервис',
            'Ремонт и обслуживание',
            isComingSoon: true,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Функция в разработке')),
              );
            },
          ),
          const SizedBox(height: 12),
          
          _buildServiceCard(
            Icons.search,
            AppColors.uiPurple,
            'Диагностика',
            'Компьютерная диагностика',
            isComingSoon: true,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Функция в разработке')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
    IconData icon,
    Color iconColor,
    String title,
    String subtitle, {
    bool isComingSoon = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(title, style: AppTextStyles.ralewaySemiBold18),
                        if (isComingSoon) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.uiOrange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Скоро',
                              style: AppTextStyles.manropeMedium14.copyWith(
                                color: AppColors.uiOrange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.manropeMedium14.copyWith(
                        color: AppColors.uiDarkGray,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: AppColors.uiDarkGray, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  // ============ СОЗДАНИЕ ЗАПИСИ ============
  Widget _buildCarWashBookingView() {
    final carWashProvider = context.watch<CarWashProvider>();
    final carsProvider = context.watch<CarsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Выберите автомобиль', style: AppTextStyles.ralewaySemiBold18),
          const SizedBox(height: 12),
          _buildCarSelector(carsProvider),
          
          const SizedBox(height: 24),
          
          if (_selectedCarId != null) ...[
            const Text('Выберите дату', style: AppTextStyles.ralewaySemiBold18),
            const SizedBox(height: 12),
            _buildCalendar(carWashProvider),
            const SizedBox(height: 24),
          ],
          
          if (_selectedCarId != null && carWashProvider.selectedDate != null) ...[
            const Text('Выберите время', style: AppTextStyles.ralewaySemiBold18),
            const SizedBox(height: 12),
            _buildTimeSlots(carWashProvider),
            const SizedBox(height: 32),
          ],
          
          if (_selectedCarId != null &&
              carWashProvider.selectedDate != null &&
              carWashProvider.selectedTime != null)
            _buildBookButton(carWashProvider),
          
          if (carWashProvider.error != null) ...[
            const SizedBox(height: 16),
            _buildErrorMessage(carWashProvider.error!),
          ],
        ],
      ),
    );
  }

  Widget _buildCarSelector(CarsProvider carsProvider) {
    if (carsProvider.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (carsProvider.cars.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.uiOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.uiOrange.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.directions_car_outlined, size: 48, color: AppColors.uiOrange),
            const SizedBox(height: 12),
            Text(
              'У вас нет добавленных автомобилей',
              style: AppTextStyles.manropeMedium16.copyWith(color: AppColors.uiOrange),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Добавьте автомобиль в разделе "Профиль"',
              style: AppTextStyles.manropeMedium14.copyWith(color: AppColors.uiDarkGray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: carsProvider.cars.map((car) {
        final isSelected = _selectedCarId == car.id;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCarId = isSelected ? null : car.id;
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.uiBlue.withValues(alpha: 0.1)
                  : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.uiBlue : const Color(0xFFE0E0E0),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.uiBlue
                        : AppColors.uiBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.directions_car,
                    color: isSelected ? Colors.white : AppColors.uiBlue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${car.brand} ${car.model}',
                        style: AppTextStyles.ralewaySemiBold18.copyWith(
                          color: isSelected ? AppColors.uiBlue : AppColors.uiBlack,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        car.licensePlate,
                        style: AppTextStyles.manropeMedium14.copyWith(
                          color: AppColors.uiDarkGray,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppColors.uiBlue : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? AppColors.uiBlue : const Color(0xFFE0E0E0),
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendar(CarWashProvider carWashProvider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.now(),
        lastDay: DateTime.now().add(const Duration(days: 60)),
        focusedDay: carWashProvider.selectedDate ?? DateTime.now(),
        selectedDayPredicate: (day) {
          return isSameDay(carWashProvider.selectedDate, day);
        },
        onDaySelected: (selectedDay, focusedDay) {
          carWashProvider.setSelectedDate(selectedDay);
        },
        calendarFormat: CalendarFormat.month,
        locale: 'ru_RU',
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: AppTextStyles.ralewaySemiBold18,
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: AppColors.uiBlue.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: AppColors.uiBlue,
            shape: BoxShape.circle,
          ),
          defaultTextStyle: AppTextStyles.manropeMedium14,
          weekendTextStyle: AppTextStyles.manropeMedium14.copyWith(
            color: AppColors.uiOrange,
          ),
          outsideTextStyle: AppTextStyles.manropeMedium14.copyWith(
            color: AppColors.uiDarkGray,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSlots(CarWashProvider carWashProvider) {
    if (carWashProvider.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (carWashProvider.availableSlots.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.uiOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.uiOrange),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'На выбранную дату нет свободных слотов',
                style: AppTextStyles.manropeMedium14.copyWith(
                  color: AppColors.uiOrange,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: carWashProvider.availableSlots.map((slot) {
        final isSelected = carWashProvider.selectedTime == slot;
        final formattedTime = _formatTime(slot);

        return InkWell(
          onTap: () => carWashProvider.setSelectedTime(slot),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.uiBlue : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.uiBlue : const Color(0xFFE0E0E0),
                width: 2,
              ),
            ),
            child: Text(
              formattedTime,
              style: AppTextStyles.manropeMedium16.copyWith(
                color: isSelected ? Colors.white : AppColors.uiBlack,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBookButton(CarWashProvider carWashProvider) {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton(
        onPressed: carWashProvider.isLoading
            ? null
            : () async {
                final success = await carWashProvider.createBooking(_selectedCarId!);

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Запись успешно создана!'),
                      backgroundColor: AppColors.uiGreen,
                    ),
                  );
                  setState(() => _selectedCarId = null);
                  _navigateToView(ServiceView.carWashList);
                } else if (carWashProvider.error != null && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(carWashProvider.error!),
                      backgroundColor: AppColors.uiOrange,
                    ),
                  );
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.uiBlue,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: carWashProvider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'ЗАПИСАТЬСЯ',
                style: AppTextStyles.buttonText,
              ),
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.uiOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.uiOrange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.manropeMedium14.copyWith(
                color: AppColors.uiOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============ СПИСОК ЗАПИСЕЙ ============
  Widget _buildCarWashListView() {
    final carWashProvider = context.watch<CarWashProvider>();

    if (carWashProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (carWashProvider.myBookings.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: carWashProvider.myBookings.length,
      itemBuilder: (context, index) {
        final booking = carWashProvider.myBookings[index];
        return _buildBookingCard(booking, carWashProvider);
      },
    );
  }

  Widget _buildBookingCard(CarWashBooking booking, CarWashProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Запись №${booking.id}', style: AppTextStyles.ralewaySemiBold18),
                _buildStatusBadge(booking.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 20, color: AppColors.uiBlue),
                const SizedBox(width: 8),
                Text(booking.formattedDate, style: AppTextStyles.manropeMedium16),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 20, color: AppColors.uiBlue),
                const SizedBox(width: 8),
                Text(booking.formattedTime, style: AppTextStyles.manropeMedium16),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.directions_car, size: 20, color: AppColors.uiDarkGray),
                const SizedBox(width: 8),
                Text(
                  'Автомобиль ID: ${booking.carId}',
                  style: AppTextStyles.manropeMedium14.copyWith(
                    color: AppColors.uiDarkGray,
                  ),
                ),
              ],
            ),
            if (booking.canBeCancelled) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _cancelBooking(booking, provider),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.uiOrange,
                    side: const BorderSide(color: AppColors.uiOrange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Отменить запись'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = AppColors.uiOrange;
        text = 'Ожидает';
        break;
      case 'confirmed':
        color = AppColors.uiBlue;
        text = 'Подтверждена';
        break;
      case 'completed':
        color = AppColors.uiGreen;
        text = 'Завершена';
        break;
      case 'cancelled':
        color = AppColors.uiOrange;
        text = 'Отменена';
        break;
      default:
        color = AppColors.uiDarkGray;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: AppTextStyles.manropeMedium14.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 80,
            color: AppColors.uiDarkGray,
          ),
          const SizedBox(height: 16),
          Text(
            'У вас пока нет записей',
            style: AppTextStyles.ralewaySemiBold18.copyWith(
              color: AppColors.uiDarkGray,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _navigateToView(ServiceView.carWashBooking),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.uiBlue,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Создать запись',
              style: AppTextStyles.buttonText,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelBooking(CarWashBooking booking, CarWashProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Отменить запись?'),
        content: const Text('Вы уверены, что хотите отменить эту запись?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Нет'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Да'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await provider.cancelBooking(booking.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Запись успешно отменена')),
        );
      }
    }
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    if (parts.length >= 2) {
      return '${parts[0]}:${parts[1]}';
    }
    return time;
  }
}

// ============ ENUM ДЛЯ СОСТОЯНИЙ ============
enum ServiceView {
  menu,
  carWashBooking,
  carWashList,
}
