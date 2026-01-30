import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../register/register_screen.dart';
import '../main/main_screen.dart';

/// Экран авторизации - аналог AuthActivity.kt
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phoneController = TextEditingController();
  final _code1Controller = TextEditingController();
  final _code2Controller = TextEditingController();
  final _code3Controller = TextEditingController();
  final _code4Controller = TextEditingController();

  final _code1Focus = FocusNode();
  final _code2Focus = FocusNode();
  final _code3Focus = FocusNode();
  final _code4Focus = FocusNode();

  bool _isCodeMode = false;
  bool _consentChecked = false;
  String _phoneNumber = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _code1Controller.dispose();
    _code2Controller.dispose();
    _code3Controller.dispose();
    _code4Controller.dispose();
    _code1Focus.dispose();
    _code2Focus.dispose();
    _code3Focus.dispose();
    _code4Focus.dispose();
    super.dispose();
  }

  String _formatPhone(String text) {
    final digits = text.replaceAll(RegExp(r'[^\d]'), '');
    final buffer = StringBuffer();
    const mask = '(###) ###-##-##';

    int digitIndex = 0;
    for (int i = 0; i < mask.length && digitIndex < digits.length; i++) {
      if (mask[i] == '#') {
        buffer.write(digits[digitIndex]);
        digitIndex++;
      } else {
        buffer.write(mask[i]);
      }
    }

    return buffer.toString();
  }

  String _getCleanPhone() {
    return _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  }

  bool _isPhoneValid() {
    return _getCleanPhone().length >= 10;
  }

  bool _isCodeComplete() {
    return _code1Controller.text.isNotEmpty &&
        _code2Controller.text.isNotEmpty &&
        _code3Controller.text.isNotEmpty &&
        _code4Controller.text.isNotEmpty;
  }

  String _getCode() {
    return '${_code1Controller.text}${_code2Controller.text}'
        '${_code3Controller.text}${_code4Controller.text}';
  }

  void _clearCode() {
    _code1Controller.clear();
    _code2Controller.clear();
    _code3Controller.clear();
    _code4Controller.clear();
    _code1Focus.requestFocus();
  }

  Future<void> _handleSubmit() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (_isCodeMode) {
      if (!_isCodeComplete()) return;

      final code = _getCode();
      final result = await authProvider.verifyCode(code);

      if (!mounted) return;

      if (result != null && result.accessToken != null) {
        _showSuccess('Вы успешно авторизованы!');
        await _checkUserProfile();
      } else {
        _showError(authProvider.error ?? 'Неверный код');
        _clearCode();
      }
    } else {
      if (!_isPhoneValid() || !_consentChecked) return;

      final success = await authProvider.sendCode(_getCleanPhone());

      if (!mounted) return;

      if (success) {
        setState(() {
          _isCodeMode = true;
          _phoneNumber = _getCleanPhone();
        });
        _showSuccess('Код отправлен на номер +7$_phoneNumber');
      } else {
        _showError(authProvider.error ?? 'Ошибка отправки кода');
      }
    }
  }

  Future<void> _checkUserProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = await authProvider.getUserProfile();

    if (!mounted) return;

    if (user != null) {
      // Проверяем заполненность профиля
      if (user.firstName == null || user.firstName!.isEmpty) {
        // Профиль не заполнен - идём на регистрацию
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RegisterScreen()),
        );
      } else {
        // Профиль заполнен - идём на главный экран
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    } else {
      // Ошибка загрузки профиля - идём на регистрацию
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      );
    }
  }

  void _resetToPhoneMode() {
    setState(() {
      _isCodeMode = false;
      _clearCode();
    });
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Логотип
              _buildLogo(),
              const SizedBox(height: 32),
              // Заголовок и подзаголовок
              _buildTitle(),
              const SizedBox(height: 24),
              // Поле ввода (телефон или код)
              _isCodeMode ? _buildCodeInput() : _buildPhoneInput(),
              const SizedBox(height: 24),
              // Согласие (только в режиме телефона)
              if (!_isCodeMode) _buildConsent(),
              if (!_isCodeMode) const SizedBox(height: 16),
              // Кнопка
              _buildButton(),
              const SizedBox(height: 10),
              // Политика конфиденциальности
              _buildPrivacyPolicy(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return GestureDetector(
      onTap: _isCodeMode ? _resetToPhoneMode : null,
      child: Container(
        width: 342,
        height: 32,
        color: Colors.transparent,
        child: const Center(
          child: Text(
            'LUX AUTO',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.uiBlack,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    final title = _isCodeMode ? 'Введите код из SMS' : 'Добро пожаловать в мобильное приложение Люкс-Авто!';
    final subtitle = _isCodeMode
        ? 'На номер +7$_phoneNumber мы отправили SMS с кодом подтверждения'
        : 'Введите свой номер мобильного телефона и мы пришлем Вам пароль для авторизации.';

    return SizedBox(
      width: 342,
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: _isCodeMode ? 'Введите код ' : 'Добро пожаловать ',
                  style: AppTextStyles.ralewaySemiBold24,
                ),
                TextSpan(
                  text: _isCodeMode ? 'из SMS' : 'в мобильное приложение Люкс-Авто!',
                  style: AppTextStyles.ralewaySemiBold24.copyWith(
                    color: AppColors.uiBlack,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.manropeMedium16,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneInput() {
    return Container(
      width: 342,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          const Text(
            '+7',
            style: AppTextStyles.manropeMedium16Black,
          ),
          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 20,
            color: AppColors.uiDarkGray,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: AppTextStyles.manropeMedium16Black,
              decoration: const InputDecoration(
                hintText: '(000) 000-00-00',
                hintStyle: AppTextStyles.hintText,
                border: InputBorder.none,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (value) {
                final formatted = _formatPhone(value);
                if (formatted != _phoneController.text) {
                  _phoneController.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeInput() {
    return SizedBox(
      width: 249,
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCodeField(_code1Controller, _code1Focus, _code2Focus),
          const SizedBox(width: 7),
          _buildCodeField(_code2Controller, _code2Focus, _code3Focus),
          const SizedBox(width: 7),
          _buildCodeField(_code3Controller, _code3Focus, _code4Focus),
          const SizedBox(width: 7),
          _buildCodeField(_code4Controller, _code4Focus, null),
        ],
      ),
    );
  }

  Widget _buildCodeField(
    TextEditingController controller,
    FocusNode currentFocus,
    FocusNode? nextFocus,
  ) {
    return SizedBox(
      width: 57,
      height: 60,
      child: TextField(
        controller: controller,
        focusNode: currentFocus,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: AppTextStyles.manropeMedium16Black.copyWith(fontSize: 24),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: (value) {
          if (value.length == 1 && nextFocus != null) {
            nextFocus.requestFocus();
          }
          setState(() {});
        },
      ),
    );
  }

  Widget _buildConsent() {
    return SizedBox(
      width: 342,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: _consentChecked,
            onChanged: (value) {
              setState(() {
                _consentChecked = value ?? false;
              });
            },
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Подтверждаю подписание согласия на обработку персональных данных и получение рекламы. С условиями обработки персональных данных и получения рекламы, изложенными в приложении Люкс-Авто, ознакомлен и согласен',
              style: AppTextStyles.manropeMedium14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton() {
    final authProvider = Provider.of<AuthProvider>(context);
    final isEnabled = _isCodeMode
        ? _isCodeComplete() && !authProvider.isLoading
        : _isPhoneValid() && _consentChecked && !authProvider.isLoading;

    return SizedBox(
      width: 342,
      height: 72,
      child: ElevatedButton(
        onPressed: isEnabled ? _handleSubmit : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.uiOrange,
          disabledBackgroundColor: AppColors.uiOrange.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: authProvider.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                _isCodeMode ? 'ВОЙТИ' : 'ПРОДОЛЖИТЬ',
                style: AppTextStyles.buttonText,
              ),
      ),
    );
  }

  Widget _buildPrivacyPolicy() {
    return SizedBox(
      width: 341,
      height: 48,
      child: TextButton(
        onPressed: () {
          // Открыть политику конфиденциальности
        },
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
