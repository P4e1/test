# 🚀 Пошаговая инструкция по запуску проекта

## Шаг 1: Установка зависимостей

```bash
cd lux_auto_app
flutter pub get
```

Эта команда установит все необходимые пакеты из `pubspec.yaml`.

## Шаг 2: Генерация кода

Необходимо сгенерировать код для:
- JSON сериализации (для моделей Request/Response)
- Retrofit (для API Service)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

⚠️ **Важно:** Эту команду нужно запускать **каждый раз** после:
- Добавления новых моделей
- Изменения существующих моделей
- Добавления новых API endpoints

## Шаг 3: Проверка проекта

```bash
# Анализ кода на ошибки
flutter analyze

# Форматирование кода
flutter format .
```

## Шаг 4: Запуск приложения

```bash
# Запуск на эмуляторе/устройстве
flutter run

# Запуск в режиме release (быстрее)
flutter run --release

# Запуск на конкретном устройстве
flutter devices  # показать список устройств
flutter run -d <device_id>
```

## 📝 Что делать, если возникают ошибки

### Ошибка: "No pubspec.yaml file found"
```bash
# Убедитесь, что вы находитесь в правильной директории
cd lux_auto_app
pwd  # должно показать путь с lux_auto_app в конце
```

### Ошибка при генерации кода
```bash
# Очистите кеш и попробуйте снова
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Проблемы с зависимостями
```bash
# Обновите зависимости
flutter pub upgrade

# Или очистите и установите заново
flutter clean
rm pubspec.lock
flutter pub get
```

## 🔄 Режим автоматической генерации

Если вы часто меняете модели, используйте watch mode:

```bash
flutter pub run build_runner watch
```

Код будет автоматически перегенерироваться при каждом изменении файлов.

## ✅ Проверка успешной установки

После выполнения всех шагов должны появиться файлы:
- `lib/data/requests/login_request.g.dart`
- `lib/data/responses/login_response.g.dart`
- `lib/data/api/api_service.g.dart`

Если эти файлы есть - всё готово! 🎉

## 🐛 Дополнительные полезные команды

```bash
# Показать информацию о Flutter
flutter doctor

# Показать подключенные устройства
flutter devices

# Очистка проекта
flutter clean

# Обновление Flutter SDK
flutter upgrade

# Запуск тестов
flutter test
```

## 📱 Минимальные требования

- ✅ Flutter SDK 3.0.0 или выше
- ✅ Dart SDK 3.0.0 или выше
- ✅ Android Studio / VS Code с Flutter плагином
- ✅ Android эмулятор или физическое устройство

## 🆘 Нужна помощь?

Если что-то не работает:
1. Проверьте версию Flutter: `flutter --version`
2. Запустите диагностику: `flutter doctor -v`
3. Проверьте логи: `flutter run -v` (verbose mode)
