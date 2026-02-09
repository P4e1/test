import 'package:flutter/foundation.dart';
import '../data/models/document_model.dart';

class DocumentsProvider extends ChangeNotifier {
  List<Document> _documents = [];
  bool _isLoading = false;
  String? _error;

  List<Document> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Заглушка: Загрузить документы
  Future<void> loadDocuments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Имитация задержки API
    await Future.delayed(const Duration(milliseconds: 500));

    // Заглушка: тестовые данные
    _documents = [
      Document(
        id: 1,
        type: 'registrationCertificate',
        title: 'Свидетельство о регистрации',
        data: {
          'Серия': '77 АА',
          'Номер': '123456',
        },
      ),
      Document(
        id: 2,
        type: 'osagoPolicy',
        title: 'Полис ОСАГО',
        data: {
          'Серия': 'ХХХ',
          'Номер': '1234567890',
        },
      ),
    ];

    _isLoading = false;
    notifyListeners();
    debugPrint('DocumentsProvider: Loaded ${_documents.length} documents (mock)');
  }

  // Заглушка: Добавить документ
  Future<bool> addDocument(String type, String title, Map<String, String> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Имитация задержки API
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final newDoc = Document(
        id: DateTime.now().millisecondsSinceEpoch, // Генерируем ID
        type: type,
        title: title,
        data: data,
      );

      _documents.add(newDoc);
      _isLoading = false;
      notifyListeners();
      debugPrint('DocumentsProvider: Document added (mock)');
      return true;
    } catch (e) {
      _error = 'Ошибка добавления документа';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Заглушка: Удалить документ
  Future<bool> deleteDocument(int id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _documents.removeWhere((doc) => doc.id == id);
    _isLoading = false;
    notifyListeners();
    debugPrint('DocumentsProvider: Document deleted (mock)');
    return true;
  }

  // Очистить документы
  void clearDocuments() {
    _documents = [];
    _error = null;
    notifyListeners();
  }
}
