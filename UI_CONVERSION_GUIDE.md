# 🎨 Руководство по конвертации UI из Android в Flutter

## ✅ Что уже сделано:

### 1. Инфраструктура (100%)
- ✅ API Client (Dio)
- ✅ Token Manager
- ✅ Phone Manager
- ✅ Все модели Request/Response
- ✅ API Service (Retrofit)

### 2. Тема и стили (100%)
- ✅ `app_colors.dart` - все цвета из colors.xml
- ✅ `app_text_styles.dart` - стили текста (Raleway, Manrope)
- ✅ `app_theme.dart` - полная конфигурация темы

### 3. State Management (100%)
- ✅ `auth_provider.dart` - управление авторизацией

---

## 🚧 Что нужно доделать:

### Экраны (0-30% готовности)

#### 1. **Auth Screen** (`lib/screens/auth/auth_screen.dart`)

**Основная логика:**
```dart
class AuthScreen extends StatefulWidget {
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phoneController = TextEditingController();
  final _code1Controller = TextEditingController();
  final _code2Controller = TextEditingController();
  final _code3Controller = TextEditingController();
  final _code4Controller = TextEditingController();
  
  bool _isCodeMode = false;
  bool _consentChecked = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Logo
            _buildLogo(),
            
            // Title and subtitle
            _buildTitle(),
            
            // Phone input or code input
            _isCodeMode ? _buildCodeInput() : _buildPhoneInput(),
            
            // Consent checkbox (только в phone mode)
            if (!_isCodeMode) _buildConsent(),
            
            // Button
            _buildButton(),
            
            // Privacy policy link
            _buildPrivacyLink(),
          ],
        ),
      ),
    );
  }
}
```

**Ключевые виджеты:**

1. **Phone Input с маской:**
```dart
TextField(
  controller: _phoneController,
  decoration: InputDecoration(
    prefixText: '+7 ',
    hintText: '(000) 000-00-00',
  ),
  keyboardType: TextInputType.phone,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    PhoneMaskFormatter(), // Нужно создать
  ],
)
```

2. **Code Input (4 поля):**
```dart
Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    _buildCodeField(_code1Controller, _code2FocusNode),
    SizedBox(width: 8),
    _buildCodeField(_code2Controller, _code3FocusNode),
    SizedBox(width: 8),
    _buildCodeField(_code3Controller, _code4FocusNode),
    SizedBox(width: 8),
    _buildCodeField(_code4Controller, null),
  ],
)

Widget _buildCodeField(TextEditingController controller, FocusNode? nextFocus) {
  return SizedBox(
    width: 57,
    height: 60,
    child: TextField(
      controller: controller,
      focusNode: currentFocus,
      textAlign: TextAlign.center,
      maxLength: 1,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onChanged: (value) {
        if (value.length == 1 && nextFocus != null) {
          nextFocus.requestFocus();
        }
      },
    ),
  );
}
```

3. **Button с Provider:**
```dart
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    return ElevatedButton(
      onPressed: authProvider.isLoading ? null : () async {
        if (_isCodeMode) {
          final code = _code1Controller.text +
                       _code2Controller.text +
                       _code3Controller.text +
                       _code4Controller.text;
          final result = await authProvider.verifyCode(code);
          if (result != null) {
            // Переход к следующему экрану
            _checkUserProfile(context, result.accessToken!);
          }
        } else {
          final success = await authProvider.sendCode(_phoneController.text);
          if (success) {
            setState(() => _isCodeMode = true);
          }
        }
      },
      child: Text(_isCodeMode ? 'ВОЙТИ' : 'ПРОДОЛЖИТЬ'),
    );
  },
)
```

---

#### 2. **Register Screen** (`lib/screens/auth/register_screen.dart`)

**Поля:**
- Имя (с валидацией)
- Фамилия (с валидацией)
- Отчество (с валидацией)
- Дата рождения (DatePicker)
- Марка авто (опционально)
- Модель авто (опционально)
- ГРЗ (опционально)

**Валидация:**
```dart
String? _validateName(String? value) {
  if (value == null || value.isEmpty) {
    return 'Поле обязательно для заполнения';
  }
  if (value.length < 2) {
    return 'Минимум 2 символа';
  }
  if (!RegExp(r'^[а-яА-ЯёЁa-zA-Z\s-]+$').hasMatch(value)) {
    return 'Только буквы';
  }
  return null;
}
```

**DatePicker:**
```dart
InkWell(
  onTap: () async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime.now().subtract(Duration(days: 365 * 100)),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _birthDate = date);
    }
  },
  child: InputDecorator(
    decoration: InputDecoration(
      labelText: 'Дата рождения',
      prefixIcon: Icon(Icons.calendar_today),
    ),
    child: Text(
      _birthDate != null
          ? DateFormat('dd.MM.yyyy').format(_birthDate!)
          : 'Выберите дату',
    ),
  ),
)
```

---

#### 3. **Main Screen** (`lib/screens/main/main_screen.dart`)

```dart
class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 2; // Начинаем с профиля
  
  final List<Widget> _tabs = [
    HomeTab(),
    SalonTab(),
    ServicesTab(),
    SupportTab(),
    ProfileTab(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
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
    );
  }
}
```

---

#### 4. **Profile Tab** (`lib/widgets/tabs/profile_tab.dart`)

**Структура:**
```dart
class ProfileTab extends StatefulWidget {
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  GetUserResponse? _userData;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  Future<void> _loadUserData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = await authProvider.getUserProfile();
    if (user != null) {
      setState(() => _userData = user);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Black header with rounded bottom
        _buildHeader(),
        
        // Menu items
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(24),
            children: [
              _buildMenuItem(
                icon: Icons.folder,
                title: 'Мои обращения\nи записи',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.directions_car,
                title: 'Мои автомобили',
                onTap: () {},
              ),
              // ... другие пункты
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildHeader() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.uiBlack,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              // Icons row (back, logo, settings, notifications)
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.settings, color: Colors.white),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(Icons.notifications, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
              SizedBox(height: 32),
              // Avatar and name
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 32),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Личный кабинет',
                          style: TextStyle(
                            color: AppColors.uiGray,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _userData?.fullName ?? 'Загрузка...',
                          style: AppTextStyles.ralewaySemiBold28,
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
}
```

---

## 📋 Чек-лист конвертации:

### Экраны
- [ ] AuthScreen - авторизация по телефону + SMS код
- [ ] RegisterScreen - регистрация с валидацией
- [ ] MainScreen - контейнер с BottomNavigationBar
- [ ] HomeTab - главная страница
- [ ] ProfileTab - профиль с меню
- [ ] ServicesTab - услуги с подменю
- [ ] SalonTab - каталог автомобилей
- [ ] SupportTab - тех поддержка

### Виджеты
- [ ] CustomButton - кнопка с загрузкой
- [ ] CustomTextField - поле ввода с иконкой и ошибкой
- [ ] CustomHeader - черный header с rounded corners
- [ ] MenuItem - элемент меню с иконкой и стрелкой
- [ ] PhoneInputFormatter - маска для телефона
- [ ] CodeInputField - поле для одной цифры кода

### Провайдеры
- [x] AuthProvider - авторизация
- [ ] UserProvider - данные пользователя
- [ ] CarsProvider - управление автомобилями

---

## 🎯 Приоритеты:

1. **Сначала:** AuthScreen + RegisterScreen + MainScreen
2. **Потом:** ProfileTab (самый сложный)
3. **Последние:** HomeTab, ServicesTab, SalonTab, SupportTab

---

## 💡 Полезные пакеты:

```yaml
dependencies:
  # Уже есть
  provider: ^6.1.1
  dio: ^5.4.0
  
  # Добавить
  mask_text_input_formatter: ^2.5.0  # Маски для ввода
  intl: ^0.18.1  # Форматирование дат (уже есть)
  image_picker: ^1.0.4  # Выбор аватара
  cached_network_image: ^3.3.0  # Уже есть
```

---

## 🚀 Быстрый старт:

1. Начните с создания `auth_screen.dart`
2. Используйте `AuthProvider` для логики
3. Скопируйте структуру из Kotlin файлов
4. Адаптируйте UI под Flutter виджеты

**Удачи!** 🎉
