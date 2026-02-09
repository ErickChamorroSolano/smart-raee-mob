# Smart RAEE - Sistema de Gestión de Residuos de Aparatos Eléctricos y Electrónicos

[![Flutter](https://img.shields.io/badge/Flutter-3.16.0-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-10.7.0-orange.svg)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 📋 Descripción

Smart RAEE es una aplicación móvil desarrollada en Flutter que facilita la gestión y análisis de residuos de aparatos eléctricos y electrónicos (RAEE). La aplicación permite a operadores registrar conteos de aparatos y a analistas revisar y gestionar muestras para análisis.

## 🚀 Características Principales

### 👥 Roles de Usuario
- **Operador**: Registra conteos de aparatos por color y tipo
- **Analista**: Gestiona muestras, fracciones y análisis de residuos
- **Analista-Gestor**: Acceso combinado para análisis y gestión

### 🔧 Funcionalidades Clave
- ✅ Autenticación segura con Firebase Auth
- ✅ Gestión de gestores de residuos
- ✅ Conteo automático de aparatos por color
- ✅ Análisis de muestras y fracciones
- ✅ Sistema de solicitudes para nuevos RAEE
- ✅ Notificaciones push con Firebase Cloud Messaging
- ✅ Validaciones robustas de datos
- ✅ Manejo centralizado de errores
- ✅ Logging profesional para debugging

## 🛠️ Tecnologías Utilizadas

### Frontend
- **Flutter 3.16.0** - Framework de desarrollo móvil
- **Dart** - Lenguaje de programación
- **Material Design** - Sistema de diseño

### Backend & Servicios
- **Firebase Authentication** - Autenticación de usuarios
- **Cloud Firestore** - Base de datos NoSQL
- **Firebase Cloud Functions** - Funciones serverless
- **Firebase Cloud Messaging** - Notificaciones push

### Dependencias Principales
```yaml
dependencies:
  flutter: 3.16.0
  firebase_core: ^3.15.1
  cloud_firestore: ^5.6.11
  firebase_auth: ^5.6.2
  cloud_functions: ^5.6.1
  firebase_messaging: ^15.2.9
  flutter_spinkit: ^5.1.0
  auto_size_text: ^3.0.0
  font_awesome_flutter: ^10.1.0
```

## 📱 Instalación y Configuración

### Prerrequisitos
- Flutter SDK 3.16.0 o superior
- Dart SDK 3.2.0 o superior
- Android Studio / VS Code
- Cuenta de Firebase

### Pasos de Instalación

1. **Clonar el repositorio**
   ```bash
   git clone git@github.com:ecocomputo/smart-raee-mob.git
   cd srmob-clone
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar Firebase**
   - Crear proyecto en [Firebase Console](https://console.firebase.google.com/)
   - Descargar `google-services.json` y colocarlo en `android/app/`
   - Configurar reglas de Firestore según el archivo `docs/FIREBASE_DATABASE_DOCUMENTATION.md`

4. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

## 🏗️ Arquitectura del Proyecto

```
lib/
├── bloc/                    # Gestión de estado (BLoC)
│   ├── SecurityBloc.dart   # Autenticación y seguridad
│   └── VersionBloc.dart    # Control de versiones
├── model/                   # Modelos de datos
│   ├── Usuario.dart        # Modelo de usuario
│   └── Gestor.dart         # Modelo de gestor
├── pages/                   # Pantallas de la aplicación
│   ├── analista/           # Módulo de analista
│   ├── operador/           # Módulo de operador
│   ├── analista_gestor/    # Módulo combinado
│   └── login.dart          # Pantalla de login
├── provider/               # Proveedores de estado
│   └── AppBlocProvider.dart
├── utils/                  # Utilidades
│   ├── logger.dart         # Sistema de logging
│   ├── error_handler.dart  # Manejo de errores
│   ├── validators.dart     # Validaciones
│   └── null_safety_utils.dart
├── widget/                 # Widgets reutilizables
│   ├── ToastWidget.dart    # Mensajes toast
│   ├── LoadingWidget.dart  # Indicadores de carga
│   ├── ConfirmationDialog.dart
│   └── WaitingWidget.dart
└── main.dart              # Punto de entrada
```

## 🔐 Configuración de Seguridad

### Firebase Security Rules
```javascript
// Ejemplo de reglas para Firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuarios pueden leer/escribir solo sus propios datos
    match /usuario/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Gestores son de solo lectura para usuarios autenticados
    match /gestor/{gestorId} {
      allow read: if request.auth != null;
    }
  }
}
```

## 📊 Estructura de Datos

### Colecciones de Firestore
- **usuario**: Información de usuarios y sus roles
- **gestor**: Gestores de residuos autorizados
- **aparato**: Tipos de aparatos RAEE
- **analisis**: Muestras y análisis realizados
- **conteo**: Registros de conteo por operadores
- **solicitudes**: Solicitudes de nuevos RAEE

## 🧪 Testing

### Ejecutar Tests
```bash
# Tests unitarios
flutter test

# Tests de widgets
flutter test test/widget_test.dart

# Cobertura de código
flutter test --coverage
```

## 📝 Logging y Debugging

La aplicación utiliza un sistema de logging profesional con diferentes niveles:

```dart
// Ejemplos de uso
AppLogger.info("Información general");
AppLogger.debug("Información de debugging");
AppLogger.warning("Advertencias");
AppLogger.error("Errores críticos");
AppLogger.success("Operaciones exitosas");
AppLogger.auth("Eventos de autenticación");
AppLogger.firebase("Operaciones de Firebase");
```

## 🚀 Despliegue

### Android
```bash
# Generar APK de release
flutter build apk --release

# Generar App Bundle
flutter build appbundle --release
```

### iOS
```bash
# Generar para iOS
flutter build ios --release
```

## 🤝 Contribución

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## 📞 Soporte

Para soporte técnico o preguntas sobre el proyecto:
- 📧 Email: osedhelu@gmail.com
- 📱 WhatsApp: +57 301 7520484
- 🌐 Web: https://smart-raee.firebaseapp.com/

## 🙏 Agradecimientos

- Equipo de desarrollo Smart RAEE
- Comunidad Flutter
- Firebase por su excelente documentación
- Contribuidores del proyecto

---

**Desarrollado con ❤️ por el equipo Smart RAEE**
