import 'package:shared_preferences/shared_preferences.dart';

/// Менеджер для работы с номером телефона текущего пользователя
class PhoneManager {
  static const String _phoneKey = 'current_phone';

  /// Сохраняет номер телефона текущего пользователя
  /// [phone] - номер телефона в любом формате
  Future<void> savePhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_phoneKey, phone);
  }

  /// Возвращает сохранённый номер телефона
  /// Возвращает null, если номер не сохранён
  Future<String?> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey);
  }

  /// Очищает сохранённый номер телефона (например, при выходе из аккаунта)
  Future<void> clearPhone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_phoneKey);
  }

  /// Проверяет, есть ли сохраненный номер телефона
  Future<bool> hasPhone() async {
    final phone = await getPhone();
    return phone != null && phone.isNotEmpty;
  }
}
