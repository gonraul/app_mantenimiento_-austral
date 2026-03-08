// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pdf_document.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'pdfs'; // Nombre de tu colección

  /// Obtiene todos los PDFs ordenados por título
  Stream<List<PdfDocument>> getAllPdfs() {
    return _db
        .collection(_collection)
        .orderBy('title')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PdfDocument.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  /// Busca PDFs cuyo array 'tags' contenga alguna de las palabras clave
  Future<List<PdfDocument>> searchByTag(String keyword) async {
    if (keyword.trim().isEmpty) return [];

    final String lowerKeyword = keyword.trim().toLowerCase();

    final QuerySnapshot snapshot = await _db
        .collection(_collection)
        .where('tags', arrayContains: lowerKeyword)
        .orderBy('title')
        .get();

    return snapshot.docs
        .map((doc) => PdfDocument.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Stream de búsqueda en tiempo real por tag
  Stream<List<PdfDocument>> searchByTagStream(String keyword) {
    if (keyword.trim().isEmpty) {
      return getAllPdfs();
    }

    final String lowerKeyword = keyword.trim().toLowerCase();

    return _db
        .collection(_collection)
        .where('tags', arrayContains: lowerKeyword)
        .orderBy('title')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PdfDocument.fromFirestore(
                doc.data(), doc.id))
            .toList());
  }
}
