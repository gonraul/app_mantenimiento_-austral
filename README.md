# 📚 Biblioteca PDF - Documentación

## Estructura de Datos en Firestore

### Colección: `pdfs`

Cada documento debe tener esta estructura:

```json
{
  "title": "Manual de Flutter 2024",
  "storagePath": "pdfs/manual-flutter-2024.pdf",
  "tags": ["flutter", "programacion", "mobile", "dart"],
  "description": "Guía completa de Flutter para desarrollo móvil",
  "thumbnailUrl": null,
  "createdAt": Timestamp
}
```

### Campos requeridos:
| Campo | Tipo | Descripción |
|-------|------|-------------|
| `title` | String | Título visible del PDF |
| `storagePath` | String | Ruta en Firebase Storage |
| `tags` | Array<String> | Etiquetas para búsqueda (en minúsculas) |

### Campos opcionales:
| Campo | Tipo | Descripción |
|-------|------|-------------|
| `description` | String | Descripción breve |
| `thumbnailUrl` | String | URL de miniatura |
| `createdAt` | Timestamp | Fecha de creación |

---

## Reglas de Firestore (`firestore.rules`)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /pdfs/{docId} {
      allow read: if true;   // Lectura pública
      allow write: if request.auth != null; // Solo usuarios autenticados pueden escribir
    }
  }
}
```

---

## Reglas de Storage (`storage.rules`)

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /pdfs/{fileName} {
      allow read: if true;   // PDFs públicos
      allow write: if request.auth != null;
    }
  }
}
```

---

## Índices de Firestore requeridos

Para que la búsqueda funcione correctamente, crear el siguiente índice compuesto:

- **Colección:** `pdfs`
- **Campo 1:** `tags` (Arrays)
- **Campo 2:** `title` (Ascending)

Ir a: Firebase Console → Firestore → Índices → Agregar índice

---

## Configuración inicial

### 1. Instalar FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### 2. Configurar Firebase en el proyecto
```bash
flutterfire configure
```
Esto reemplaza automáticamente el archivo `lib/firebase_options.dart`

### 3. Instalar dependencias
```bash
flutter pub get
```

### 4. Ejecutar en web
```bash
flutter run -d chrome
```

### 5. Ejecutar en móvil
```bash
flutter run -d android
# o
flutter run -d ios
```

---

## Agregar un PDF de ejemplo desde Firebase Console

1. Ir a **Firebase Storage** → Subir archivo PDF a `pdfs/nombre-archivo.pdf`
2. Ir a **Firestore** → Colección `pdfs` → Agregar documento:
   ```json
   {
     "title": "Mi primer documento",
     "storagePath": "pdfs/nombre-archivo.pdf",
     "tags": ["ejemplo", "prueba"],
     "description": "Documento de prueba",
     "createdAt": (usar ServerTimestamp)
   }
   ```

---

## Estructura de carpetas

```
lib/
├── main.dart                    # Punto de entrada
├── firebase_options.dart        # Config Firebase (auto-generado)
├── models/
│   └── pdf_document.dart        # Modelo de datos
├── services/
│   ├── firestore_service.dart   # CRUD Firestore
│   └── storage_service.dart     # URLs de Storage
├── screens/
│   ├── home_screen.dart         # Lista + búsqueda
│   └── pdf_viewer_screen.dart   # Visor PDF
├── widgets/
│   ├── pdf_card.dart            # Tarjeta de PDF
│   ├── pdf_card_shimmer.dart    # Skeleton loading
│   └── search_bar_widget.dart   # Barra de búsqueda
└── theme/
    └── app_theme.dart           # Tema visual
```
