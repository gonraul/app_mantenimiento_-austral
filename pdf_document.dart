// lib/models/pdf_document.dart

class PdfDocument {
  final String id;
  final String title;
  final String storagePath;
  final List<String> tags;
  final String? description;
  final DateTime? createdAt;
  final String? thumbnailUrl;

  PdfDocument({
    required this.id,
    required this.title,
    required this.storagePath,
    required this.tags,
    this.description,
    this.createdAt,
    this.thumbnailUrl,
  });

  factory PdfDocument.fromFirestore(Map<String, dynamic> data, String id) {
    return PdfDocument(
      id: id,
      title: data['title'] ?? 'Sin título',
      storagePath: data['storagePath'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      description: data['description'],
      thumbnailUrl: data['thumbnailUrl'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'storagePath': storagePath,
      'tags': tags,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'createdAt': createdAt,
    };
  }
}
