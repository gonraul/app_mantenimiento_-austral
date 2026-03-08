// lib/services/storage_service.dart

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Obtiene la URL de descarga de un PDF desde Storage
  Future<String> getPdfDownloadUrl(String storagePath) async {
    try {
      final ref = _storage.ref(storagePath);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      throw Exception('No se pudo obtener la URL del PDF: $e');
    }
  }

  /// Obtiene la URL de una miniatura si existe
  Future<String?> getThumbnailUrl(String storagePath) async {
    try {
      // Asume que las miniaturas están en una carpeta 'thumbnails/'
      final thumbnailPath = storagePath.replaceAll('.pdf', '_thumb.jpg');
      final ref = _storage.ref('thumbnails/$thumbnailPath');
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }
}
