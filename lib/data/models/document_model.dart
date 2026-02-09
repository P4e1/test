class Document {
  final int id;
  final String type; // Тип документа
  final String title; // Название
  final Map<String, String> data; // Данные документа

  Document({
    required this.id,
    required this.type,
    required this.title,
    required this.data,
  });

  // Копирование с изменениями
  Document copyWith({
    int? id,
    String? type,
    String? title,
    Map<String, String>? data,
  }) {
    return Document(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      data: data ?? this.data,
    );
  }
}

// Типы документов
enum DocumentType {
  registrationCertificate('Свидетельство о регистрации'),
  ownerPassport('Паспорт нового владельца'),
  ownershipDocument('Документ о праве собственности'),
  osagoPolicy('Полис ОСАГО');

  final String displayName;
  const DocumentType(this.displayName);
}
