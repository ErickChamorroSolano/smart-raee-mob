import 'package:flutter/foundation.dart';

/// Sistema de logging profesional para Smart RAEE
///
/// Este logger proporciona diferentes niveles de logging con colores
/// y categorías específicas para facilitar el debugging y monitoreo
/// de la aplicación.
///
/// ## Características:
/// - ✅ Diferentes niveles de logging (info, debug, warning, error, success)
/// - ✅ Categorías específicas (auth, firebase, operacion, analisis)
/// - ✅ Colores diferenciados para cada tipo de mensaje
/// - ✅ Información de contexto (archivo, línea, timestamp)
/// - ✅ Soporte para errores con stack trace
///
/// ## Uso básico:
/// ```dart
/// AppLogger.info("Información general");
/// AppLogger.debug("Información de debugging");
/// AppLogger.warning("Advertencia");
/// AppLogger.error("Error crítico");
/// AppLogger.success("Operación exitosa");
/// ```
///
/// ## Categorías específicas:
/// ```dart
/// AppLogger.auth("Usuario autenticado: ${user.email}");
/// AppLogger.firebase("Operación de Firestore completada");
/// AppLogger.operacion("Conteo registrado: ${conteo.id}");
/// AppLogger.analisis("Muestra analizada: ${muestra.id}");
/// AppLogger.gestor("Gestor seleccionado: ${gestor.id}");
/// ```
///
/// ## Logging de errores:
/// ```dart
/// try {
///   // código que puede fallar
/// } catch (e, stackTrace) {
///   AppLogger.error(
///     "Error en operación crítica: $e",
///     error: e,
///     stackTrace: stackTrace,
///   );
/// }
/// ```
class AppLogger {
  /// Log de información general
  ///
  /// [message] - Mensaje a registrar
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void info(String message, {Object? error, StackTrace? stackTrace}) {
    _log('ℹ️ INFO', message, 0xFF2196F3, error, stackTrace);
  }

  /// Log de información de debugging
  ///
  /// [message] - Mensaje de debug a registrar
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void debug(String message, {Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      _log('🔍 DEBUG', message, 0xFF9E9E9E, error, stackTrace);
    }
  }

  /// Log de advertencias
  ///
  /// [message] - Mensaje de advertencia a registrar
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _log('⚠️ WARNING', message, 0xFFFF9800, error, stackTrace);
  }

  /// Log de errores críticos
  ///
  /// [message] - Mensaje de error a registrar
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log('❌ ERROR', message, 0xFFF44336, error, stackTrace);
  }

  /// Log de operaciones exitosas
  ///
  /// [message] - Mensaje de éxito a registrar
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void success(String message, {Object? error, StackTrace? stackTrace}) {
    _log('✅ SUCCESS', message, 0xFF4CAF50, error, stackTrace);
  }

  /// Log específico para eventos de autenticación
  ///
  /// [message] - Mensaje relacionado con autenticación
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void auth(String message, {Object? error, StackTrace? stackTrace}) {
    _log('🔐 AUTH', message, 0xFF9C27B0, error, stackTrace);
  }

  /// Log específico para operaciones de Firebase
  ///
  /// [message] - Mensaje relacionado con Firebase
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void firebase(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log('🔥 FIREBASE', message, 0xFFFF5722, error, stackTrace);
  }

  /// Log específico para operaciones de conteo
  ///
  /// [message] - Mensaje relacionado con operaciones de conteo
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void operacion(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log('📊 OPERACION', message, 0xFF3F51B5, error, stackTrace);
  }

  /// Log específico para análisis de muestras
  ///
  /// [message] - Mensaje relacionado con análisis
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void analisis(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log('🔬 ANALISIS', message, 0xFF009688, error, stackTrace);
  }

  /// Log específico para gestión de gestores
  ///
  /// [message] - Mensaje relacionado con gestores
  /// [error] - Error opcional para incluir detalles
  /// [stackTrace] - Stack trace opcional para debugging
  static void gestor(String message, {Object? error, StackTrace? stackTrace}) {
    _log('🏢 GESTOR', message, 0xFF795548, error, stackTrace);
  }

  /// Método privado para generar el log con formato consistente
  ///
  /// [level] - Nivel del log (INFO, DEBUG, etc.)
  /// [message] - Mensaje a registrar
  /// [color] - Color del emoji para diferenciar tipos
  /// [error] - Error opcional
  /// [stackTrace] - Stack trace opcional
  static void _log(
    String level,
    String message,
    int color,
    Object? error,
    StackTrace? stackTrace,
  ) {
    final timestamp = DateTime.now().toIso8601String();
    final stack = StackTrace.current;
    final caller = _getCallerInfo(stack);

    print('$level [$timestamp] $message');
    print('📍 Llamado desde: $caller');

    if (error != null) {
      print('💥 Error: $error');
    }

    if (stackTrace != null) {
      print('📚 Stack Trace:');
      print(stackTrace);
    }

    print('─' * 80);
  }

  /// Obtiene información del archivo y línea que llamó al logger
  ///
  /// [stack] - Stack trace para analizar
  /// Retorna una cadena con el formato "archivo:línea"
  static String _getCallerInfo(StackTrace stack) {
    try {
      final lines = stack.toString().split('\n');
      for (final line in lines) {
        if (line.contains('lib/') && !line.contains('logger.dart')) {
          final match = RegExp(r'lib/([^:]+):(\d+)').firstMatch(line);
          if (match != null) {
            return '${match.group(1)}:${match.group(2)}';
          }
        }
      }
    } catch (e) {
      // Si hay error al parsear, retornar información básica
    }
    return 'unknown:0';
  }
}
