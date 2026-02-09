import 'package:flutter_test/flutter_test.dart';
import 'package:araee/utils/error_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  group('ErrorHandler - Tests Unitarios', () {
    group('Manejo de errores de Firebase Auth', () {
      test('Error de usuario no encontrado', () {
        final error = FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found for that email.',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('No existe una cuenta con este email'));
        expect(suggestion, contains('Intente nuevamente'));
        expect(isRecoverable, isFalse);
      });

      test('Error de contraseña incorrecta', () {
        final error = FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password provided.',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Contraseña incorrecta'));
        expect(suggestion, contains('Intente nuevamente'));
        expect(isRecoverable, isFalse);
      });

      test('Error de red', () {
        final error = FirebaseAuthException(
          code: 'network-request-failed',
          message: 'Network error occurred.',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Error de conexión'));
        expect(suggestion, contains('Verifique su conexión a internet'));
        expect(isRecoverable, isTrue);
      });

      test('Error de demasiados intentos', () {
        final error = FirebaseAuthException(
          code: 'too-many-requests',
          message: 'Too many failed attempts.',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Demasiados intentos fallidos'));
        expect(suggestion, contains('Intente más tarde'));
        expect(isRecoverable, isTrue);
      });
    });

    group('Manejo de errores de Firestore', () {
      test('Error de documento no encontrado', () {
        final error = FirestoreException(
          'Document not found',
          code: 'not-found',
          originalError: 'Document does not exist',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Recurso no encontrado'));
        expect(suggestion, contains('Intente nuevamente'));
        expect(isRecoverable, isFalse);
      });

      test('Error de permisos denegados', () {
        final error = FirestoreException(
          'Permission denied',
          code: 'permission-denied',
          originalError: 'User does not have permission',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('No tiene permisos'));
        expect(suggestion, contains('Contacte al administrador'));
        expect(isRecoverable, isFalse);
      });
    });

    group('Manejo de errores de red', () {
      test('Error de timeout', () {
        final error = NetworkException(
          'Request timeout',
          code: 'timeout',
          originalError: 'Connection timed out',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Tiempo de espera agotado'));
        expect(suggestion, contains('Intente más tarde'));
        expect(isRecoverable, isTrue);
      });

      test('Error de conexión', () {
        final error = NetworkException(
          'No internet connection',
          code: 'no-connection',
          originalError: 'Network unreachable',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Error de conexión'));
        expect(suggestion, contains('Verifique su conexión a internet'));
        expect(isRecoverable, isTrue);
      });
    });

    group('Manejo de errores de validación', () {
      test('Error de validación', () {
        final error = ValidationException(
          'Campo requerido',
          code: 'required',
          originalError: 'Field is required',
        );

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Campo requerido'));
        expect(suggestion, contains('Verifique la información'));
        expect(isRecoverable, isFalse);
      });
    });

    group('Manejo de errores desconocidos', () {
      test('Error genérico', () {
        final error = Exception('Error desconocido');

        final message = ErrorHandler.getErrorMessage(error);
        final suggestion = ErrorHandler.getRecoverySuggestion(error);
        final isRecoverable = ErrorHandler.isRecoverableError(error);

        expect(message, contains('Error inesperado'));
        expect(suggestion, contains('Intente nuevamente'));
        expect(isRecoverable, isFalse);
      });

      test('Error nulo', () {
        final message = ErrorHandler.getErrorMessage(null);
        final suggestion = ErrorHandler.getRecoverySuggestion(null);
        final isRecoverable = ErrorHandler.isRecoverableError(null);

        expect(message, contains('Ha ocurrido un error inesperado'));
        expect(suggestion, contains('Intente nuevamente'));
        expect(isRecoverable, isFalse);
      });
    });

    group('Creación de excepciones personalizadas', () {
      test('Crear FirestoreException', () {
        final error = FirestoreException(
          'Document not found',
          code: 'not-found',
          originalError: 'Document does not exist',
        );

        expect(error.message, 'Document not found');
        expect(error.code, 'not-found');
        expect(error.originalError, 'Document does not exist');
      });

      test('Crear ValidationException', () {
        final error = ValidationException(
          'Campo requerido',
          code: 'required',
          originalError: 'Field is required',
        );

        expect(error.message, 'Campo requerido');
        expect(error.code, 'required');
        expect(error.originalError, 'Field is required');
      });

      test('Crear NetworkException', () {
        final error = NetworkException(
          'Connection failed',
          code: 'connection-error',
          originalError: 'Network unreachable',
        );

        expect(error.message, 'Connection failed');
        expect(error.code, 'connection-error');
        expect(error.originalError, 'Network unreachable');
      });

      test('Crear AuthException', () {
        final error = AuthException(
          'Authentication failed',
          code: 'auth-error',
          originalError: 'Invalid credentials',
        );

        expect(error.message, 'Authentication failed');
        expect(error.code, 'auth-error');
        expect(error.originalError, 'Invalid credentials');
      });
    });

    group('Métodos de manejo específicos', () {
      test('handleAuthError', () {
        final error = FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found',
        );

        final message = ErrorHandler.handleAuthError(error);
        expect(message, contains('No existe una cuenta con este email'));
      });

      test('handleFirestoreError', () {
        final error = 'permission-denied';
        final message = ErrorHandler.handleFirestoreError(error);
        expect(message, contains('No tiene permisos'));
      });

      test('handleNetworkError', () {
        final error = 'SocketException';
        final message = ErrorHandler.handleNetworkError(error);
        expect(message, contains('Error de conexión'));
      });

      test('handleValidationError', () {
        final error = 'required';
        final message = ErrorHandler.handleValidationError(error);
        expect(message, contains('Campo requerido'));
      });

      test('handleGeneralError', () {
        final error = Exception('Test exception');
        final message = ErrorHandler.handleGeneralError(error);
        expect(message, contains('Error inesperado'));
      });
    });
  });
}
