import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../data/requests/register_request.dart';
import '../../data/requests/create_car_request.dart';
import '../../core/managers/token_manager.dart';
import '../../core/managers/phone_manager.dart';
import '../../data/api/api_service.dart';
import '../../core/api/api_client.dart';
import '../main/main_screen.dart';

/// Экран регистрации - аналог RegisterActivity.kt
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _carBrandController = TextEditingController();
  final _carModelController = TextEditingController();
  final _licensePlateController = TextEditingController();

  DateTime? _selectedDate;
  bool _isLoading = false;

  String? _firstNameError;
  String? _lastNameError;
  String? _middleNameError;
  String? _birthDateError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _middleNameController.dispose();
    _carBrandController.dispose();
    _carModelController.dispose();
    _licensePlateController.dispose();
    super.dispose();
  }

  bool _isValidName(String name) {
    return RegExp(r'^[а-яА-ЯёЁa-zA-Z\s-]+$').hasMatch(name);
  }

  void _validateFirstName() {
    final name = _firstNameController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _firstNameError = null;
      } else if (name.length < 2) {
        _firstNameError = 'Имя должно содержать минимум 2 символа';
      } else if (!_isValidName(name)) {
        _firstNameError = 'Имя должно содержать только буквы';
      } else {
        _firstNameError = null;
      }
    });
  }

  void _validateLastName() {
    final name = _lastNameController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _lastNameError = null;
      } else if (name.length < 2) {
        _lastNameError = 'Фамилия должна содержать минимум 2 символа';
      } else if (!_isValidName(name)) {
        _lastNameError = 'Фамилия должна содержать только буквы';
      } else {
        _lastNameError = null;
      }
    });
  }

  void _validateMiddleName() {
    final name = _middleNameController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _middleNameError = null;
      } else if (name.length < 2) {
        _middleNameError = 'Отчество должно содержать минимум 2 символа';
      } else if (!_isValidName(name)) {
        _middleNameError = 'Отчество должно содержать только буквы';
      } else {
        _middleNameError = null;
      }
    });
  }

  void _validateBirthDate() {
    if (_selectedDate == null) {
      setState(() => _birthDateError = null);
      return;
    }

    final today = DateTime.now();
    final minAge = DateTime(today.year - 18, today.month, today.day);
    final maxAge = DateTime(today.year - 100, today.month, today.day);

    setState(() {
      if (_selectedDate!.isAfter(today)) {
        _birthDateError = 'Дата не может быть в будущем';
      } else if (_selectedDate!.isAfter(minAge)) {
        _birthDateError = 'Минимальный возраст для регистрации 18 лет';
      } else if (_selectedDate!.isBefore(maxAge)) {
        _birthDateError = 'Некорректная дата рождения';
      } else {
        _birthDateError = null;
      }
    });
  }

  bool _isFormValid() {
    return _firstNameController.text.trim().length >= 2 &&
        _lastNameController.text.trim().length >= 2 &&
        _middleNameController.text.trim().length >= 2 &&
        _selectedDate != null &&
        _firstNameError == null &&
        _lastNameError == null &&
        _middleNameError == null &&
        _birthDateError == null &&
        !_isLoading;
  }

  Future<void> _selectDate() async {
    final initialDate = _selectedDate ?? DateTime(DateTime.now().year - 18);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(DateTime.now().year - 100),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _validateBirthDate();
    }
  }

  Future<void> _register() async {
    if (!_isFormValid()) return;

    setState(() => _isLoading = true);

    try {
      final tokenManager = TokenManager();
      final phoneManager = PhoneManager();
      final token = await tokenManager.getToken();
      final phone = await phoneManager.getPhone();

      if (token == null || phone == null) {
        _showError('Ошибка авторизации');
        return;
      }

      final apiService = ApiService(ApiClient.dio);

      // Регистрация пользователя
      final registerRequest = RegisterRequest(
        phone: phone,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        middleName: _middleNameController.text.trim(),
        birthDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
        email: '',
        insurancePolicy: '',
        registrationCertificate: '',
        ownershipDocument: '',
      );

      await apiService.registerUser('Bearer $token', registerRequest);

      // Создание автомобиля (если данные заполнены)
      if (_hasCarData()) {
        final carRequest = CreateCarRequest(
          brand: _carBrandController.text.trim(),
          model: _carModelController.text.trim(),
          licensePlate: _licensePlateController.text.trim(),
        );
        await apiService.createCar('Bearer $token', carRequest);
      }

      if (!mounted) return;

      _showSuccess('Регистрация успешно завершена!');

      // Переход на главный экран
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } catch (e) {
      _showError('Ошибка регистрации: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _hasCarData() {
    return _carBrandController.text.trim().isNotEmpty &&
        _carModelController.text.trim().isNotEmpty &&
        _licensePlateController.text.trim().isNotEmpty;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.uiOrange,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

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
                  _buildTitle(),
                  const SizedBox(height: 24),
                  _buildTextField(
                    controller: _firstNameController,
                    label: 'Имя',
                    icon: Icons.person,
                    error: _firstNameError,
                    onChanged: (_) => _validateFirstName(),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _lastNameController,
                    label: 'Фамилия',
                    icon: Icons.edit,
                    error: _lastNameError,
                    onChanged: (_) => _validateLastName(),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _middleNameController,
                    label: 'Отчество',
                    icon: Icons.edit,
                    error: _middleNameError,
                    onChanged: (_) => _validateMiddleName(),
                  ),
                  const SizedBox(height: 16),
                  _buildDateField(),
                  const SizedBox(height: 24),
                  Text(
                    'Выберите марку и модель вашего автомобиля',
                    style: AppTextStyles.manropeMedium16Black,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _carBrandController,
                    label: 'Выберите марку автомобиля',
                    icon: Icons.directions_car,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _carModelController,
                    label: 'Выберите модель автомобиля',
                    icon: Icons.edit,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Введите ГРЗ',
                    style: AppTextStyles.manropeMedium16Black,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _licensePlateController,
                    label: 'a000aa68',
                    icon: Icons.edit,
                  ),
                  const SizedBox(height: 24),
                  _buildButton(),
                  const SizedBox(height: 8),
                  _buildPrivacyPolicy(),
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
      height: 153,
      decoration: BoxDecoration(
        color: AppColors.uiBlack,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              const Text(
                'LUX AUTO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Регистрация\nв системе',
            style: AppTextStyles.ralewaySemiBold32,
          ),
        ),
        Container(
          width: 160,
          height: 111,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.person, size: 60),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? error,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: error != null
                ? Border.all(color: AppColors.uiOrange, width: 2)
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: error != null ? AppColors.uiOrange : AppColors.uiBlack),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: AppTextStyles.manropeMedium16Black.copyWith(
                    color: error != null ? AppColors.uiOrange : AppColors.uiBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: label,
                    hintStyle: AppTextStyles.hintText,
                    border: InputBorder.none,
                  ),
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              error,
              style: AppTextStyles.errorText,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _selectDate,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: _birthDateError != null
                  ? Border.all(color: AppColors.uiOrange, width: 2)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: _birthDateError != null ? AppColors.uiOrange : AppColors.uiBlack,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('dd.MM.yyyy').format(_selectedDate!)
                        : 'Дата рождения',
                    style: _selectedDate != null
                        ? AppTextStyles.manropeMedium16Black.copyWith(
                            color: _birthDateError != null ? AppColors.uiOrange : AppColors.uiBlack,
                          )
                        : AppTextStyles.hintText,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_birthDateError != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              _birthDateError!,
              style: AppTextStyles.errorText,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton(
        onPressed: _isFormValid() ? _register : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.uiOrange,
          disabledBackgroundColor: AppColors.uiOrange.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                'ЗАРЕГИСТРИРОВАТЬСЯ',
                style: AppTextStyles.buttonText,
              ),
      ),
    );
  }

  Widget _buildPrivacyPolicy() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {},
        child: Text(
          'Согласие на обработку и политику персональных данных',
          textAlign: TextAlign.center,
          style: AppTextStyles.manropeMedium16Black.copyWith(
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
