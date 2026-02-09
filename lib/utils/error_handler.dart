import 'package:araee/utils/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Sistema centralizado de manejo de errores para Smart RAEE
class ErrorHandler {
  /// Tipos de errores comunes en la aplicación
  static const String _tag = 'ErrorHandler';

  /// Manejar errores de Firebase Auth
  static String handleAuthError(dynamic error) {
    AppLogger.error('Error de autenticación: $error');

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No existe una cuenta con este email';
        case 'wrong-password':
          return 'Contraseña incorrecta';
        case 'invalid-email':
          return 'Formato de email inválido';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada';
        case 'too-many-requests':
          return 'Demasiados intentos fallidos. Intente más tarde';
        case 'network-request-failed':
          return 'Error de conexión. Verifique su internet';
        case 'operation-not-allowed':
          return 'Operación no permitida';
        default:
          return 'Error de autenticación: ${error.message}';
      }
    }

    return 'Error inesperado de autenticación';
  }

  /// Manejar errores de Firestore
  static String handleFirestoreError(dynamic error) {
    AppLogger.error('Error de Firestore: $error');

    if (error.toString().contains('permission-denied')) {
      return 'No tiene permisos para realizar esta operación';
    } else if (error.toString().contains('not-found')) {
      return 'Recurso no encontrado';
    } else if (error.toString().contains('already-exists')) {
      return 'El recurso ya existe';
    } else if (error.toString().contains('unavailable')) {
      return 'Servicio no disponible. Intente más tarde';
    } else if (error.toString().contains('deadline-exceeded')) {
      return 'Tiempo de espera agotado. Intente nuevamente';
    }

    return 'Error de base de datos. Intente más tarde';
  }

  /// Manejar errores de red
  static String handleNetworkError(dynamic error) {
    AppLogger.error('Error de red: $error');

    if (error.toString().contains('SocketException')) {
      return 'Error de conexión. Verifique su internet';
    } else if (error.toString().contains('TimeoutException')) {
      return 'Tiempo de espera agotado. Intente más tarde';
    }

    return 'Error de conectividad. Verifique su conexión';
  }

  /// Manejar errores de validación
  static String handleValidationError(dynamic error) {
    AppLogger.error('Error de validación: $error');

    if (error.toString().contains('required')) {
      return 'Campo requerido';
    } else if (error.toString().contains('invalid')) {
      return 'Valor inválido';
    } else if (error.toString().contains('length')) {
      return 'Longitud incorrecta';
    }

    return 'Datos inválidos. Verifique la información';
  }

  /// Manejar errores generales
  static String handleGeneralError(dynamic error) {
    AppLogger.error('Error general: $error');

    if (error is Exception) {
      return 'Error inesperado: ${error.toString()}';
    }

    return 'Ha ocurrido un error inesperado';
  }

  /// Obtener mensaje de error apropiado según el tipo
  static String getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      return handleAuthError(error);
    } else if (error.toString().contains('Firestore')) {
      return handleFirestoreError(error);
    } else if (error.toString().contains('Socket') ||
        error.toString().contains('Timeout')) {
      return handleNetworkError(error);
    } else if (error.toString().contains('validation') ||
        error.toString().contains('required') ||
        error.toString().contains('invalid')) {
      return handleValidationError(error);
    } else {
      return handleGeneralError(error);
    }
  }

  /// Verificar si un error es recuperable
  static bool isRecoverableError(dynamic error) {
    if (error is FirebaseAuthException) {
      return [
        'network-request-failed',
        'too-many-requests',
      ].contains(error.code);
    }

    return error.toString().contains('network') ||
        error.toString().contains('timeout') ||
        error.toString().contains('unavailable');
  }

  /// Obtener sugerencias de recuperación
  static String getRecoverySuggestion(dynamic error) {
    if (error.toString().contains('network')) {
      return 'Verifique su conexión a internet e intente nuevamente';
    } else if (error.toString().contains('timeout')) {
      return 'La operación tardó demasiado. Intente nuevamente';
    } else if (error.toString().contains('permission')) {
      return 'Contacte al administrador para obtener permisos';
    }

    return 'Intente nuevamente o contacte soporte si el problema persiste';
  }
}

/// Excepciones personalizadas para la aplicación
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message';
}

class AuthException extends AppException {
  AuthException(super.message, {super.code, super.originalError});
}

class FirestoreException extends AppException {
  FirestoreException(super.message, {super.code, super.originalError});
}

class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

class ValidationException extends AppException {
  ValidationException(super.message, {super.code, super.originalError});
}
