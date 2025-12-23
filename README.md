# Lux Auto App

Приложение для автосервиса, автомойки и автосалона на Flutter.

## 📁 Структура проекта

```
lib/
├── main.dart                      # Точка входа
│
├── core/                          # Основная логика
│   ├── api/
│   │   └── api_client.dart       # Dio клиент с interceptors
│   ├── managers/
│   │   ├── phone_manager.dart    # Управление номером телефона
│   │   └── token_manager.dart    # Управление JWT токенами
│   └── constants/
│       └── api_constants.dart    # API URL и константы
│
├── data/                          # Слой данных
│   ├── api/
│   │   └── api_service.dart      # Retrofit API endpoints
│   ├── models/                    # Модели данных
│   ├── requests/                  # Request модели
│   │   └── login_request.dart
│   └── responses/                 # Response модели
│       └── login_response.dart
│
├── providers/                     # State management (Provider)
│
├── screens/                       # Экраны приложения
│   ├── auth/                     # Авторизация
│   └── main/                     # Главный экран
│
├── widgets/                       # Переиспользуемые виджеты
│   ├── tabs/                     # Табы (бывшие фрагменты)
│   └── common/                   # Общие виджеты
│
├── utils/                         # Утилиты
│
└── theme/                         # Тема приложения
```

## 🚀 Быстрый старт

### 1. Установка зависимостей

```bash
flutter pub get
```

### 2. Генерация кода для JSON сериализации и Retrofit

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Запуск приложения

```bash
flutter run
```

## 📦 Основные зависимости

- **provider** - State management
- **dio** - HTTP клиент
- **retrofit** - Type-safe REST client
- **json_serializable** - JSON сериализация
- **hive** - Локальная база данных для кеширования
- **flutter_secure_storage** - Безопасное хранение токенов
- **shared_preferences** - Простое key-value хранилище
- **cached_network_image** - Кеширование изображений

## 🔑 Что уже реализовано

### ✅ Инфраструктура (100%)
- ✅ API Client (Dio) с interceptors  
- ✅ Token Manager (безопасное хранение через FlutterSecureStorage)  
- ✅ Phone Manager (SharedPreferences)  
- ✅ API Service (Retrofit) со всеми endpoints  

### ✅ Модели данных (100%)
**Request модели:**
  - LoginRequest
  - RegisterRequest
  - VerifyCodeRequest
  - CreateCarRequest

**Response модели:**
  - LoginResponse
  - RegisterResponse
  - VerifyCodeResponse
  - CreateCarResponse
  - GetUserResponse (с вложенным Car)

### ✅ Тема и стили (100%)
- ✅ `app_colors.dart` - все цвета из Android colors.xml
- ✅ `app_text_styles.dart` - стили текста (Raleway, Manrope)
- ✅ `app_theme.dart` - полная конфигурация темы Material 3

### ✅ State Management (50%)
- ✅ AuthProvider (логика авторизации)
- ⏳ UserProvider (данные пользователя) - TODO
- ⏳ CarsProvider (управление автомобилями) - TODO

### ⏳ UI Экраны (0%)
**ВАЖНО:** UI экраны не созданы, так как это ~50+ файлов кода.

Смотрите **`UI_CONVERSION_GUIDE.md`** для детального руководства по созданию:
- AuthScreen (авторизация по телефону + SMS)
- RegisterScreen (регистрация с валидацией)
- MainScreen (с BottomNavigationBar)
- ProfileTab, HomeTab, ServicesTab, SalonTab, SupportTab

Все XML layouts и Kotlin Activity/Fragment файлы доступны для справки.

## 📝 TODO: Следующие шаги

### Этап 3: UI (в процессе)
Следуйте инструкциям в `UI_CONVERSION_GUIDE.md`:

**Приоритет 1:**
- [ ] AuthScreen - экран авторизации
  - Ввод телефона с маской `(000) 000-00-00`
  - Ввод 4-значного SMS кода
  - Валидация и обработка ошибок
  - Checkbox согласия на обработку данных
  
- [ ] RegisterScreen - экран регистрации
  - Поля: Имя, Фамилия, Отчество (с валидацией)
  - DatePicker для даты рождения
  - Опциональные поля: Марка, Модель, ГРЗ авто
  - Сохранение данных через API

- [ ] MainScreen - главный контейнер
  - BottomNavigationBar с 5 вкладками
  - Переключение между табами

**Приоритет 2:**
- [ ] ProfileTab - профиль пользователя
  - Загрузка данных из API
  - Аватар, имя, меню разделов
  - Кеширование данных
  
- [ ] HomeTab - главная страница
  - Приветствие
  - Быстрые действия (карточки)
  - Последние заказы

**Приоритет 3:**
- [ ] ServicesTab - услуги
- [ ] SalonTab - каталог автомобилей
- [ ] SupportTab - тех поддержка

### Дополнительные виджеты
- [ ] PhoneInputFormatter - маска телефона
- [ ] CodeInputField - поле для SMS кода
- [ ] CustomButton - кнопка с loading
- [ ] CustomTextField - поле ввода с иконкой
- [ ] CustomHeader - черный header с rounded corners
- [ ] MenuItem - элемент меню

### Провайдеры
- [ ] UserProvider - управление данными пользователя
- [ ] CarsProvider - управление автомобилями

## 🔐 API Endpoints

- `POST /auth/send-code` - Отправка кода на телефон
- `POST /auth/verify-code` - Проверка кода
- `PATCH /api/v1/users/me` - Обновление профиля
- `GET /api/v1/users/me` - Получение профиля
- `POST /api/v1/cars/` - Создание автомобиля

## 💾 Кеширование

Приложение кеширует следующие данные для работы в оффлайн-режиме:
- ✅ Данные профиля пользователя
- ✅ Список услуг
- ✅ Каталог автомобилей
- ✅ Избранное

## 🛠️ Полезные команды

```bash
# Генерация кода
flutter pub run build_runner build

# Очистка и генерация
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode (автоматическая генерация при изменениях)
flutter pub run build_runner watch

# Анализ кода
flutter analyze

# Форматирование
flutter format .
```

## 📱 Минимальные требования

- Flutter SDK: >= 3.0.0
- Dart SDK: >= 3.0.0
- Android: minSdkVersion 21
- iOS: 12.0+
