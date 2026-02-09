import 'package:flutter/material.dart';

/// Widget para mostrar mensajes toast de forma consistente en toda la aplicación
///
/// Este widget centraliza la creación de SnackBars con estilos consistentes
/// y diferentes tipos de mensajes (éxito, error, información, advertencia).
///
/// ## Uso básico:
/// ```dart
/// ToastWidget.showSuccess(context, "Operación completada");
/// ToastWidget.showError(context, "Error en la operación");
/// ToastWidget.showInfo(context, "Información importante");
/// ToastWidget.showWarning(context, "Advertencia");
/// ```
///
/// ## Mensajes con sugerencias:
/// ```dart
/// ToastWidget.showErrorWithSuggestion(
///   context,
///   "Error de conexión",
///   "Verifique su conexión a internet e intente nuevamente",
///   isRecoverable: true,
/// );
/// ```
class ToastWidget {
  /// Muestra un mensaje de éxito con icono de check y color verde
  ///
  /// [context] - Contexto de la aplicación
  /// [message] - Mensaje a mostrar
  /// [duration] - Duración del mensaje (por defecto 3 segundos)
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showSnackBar(
      context,
      message,
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  /// Muestra un mensaje de error con icono de error y color rojo
  ///
  /// [context] - Contexto de la aplicación
  /// [message] - Mensaje de error a mostrar
  /// [duration] - Duración del mensaje (por defecto 5 segundos)
  static void showError(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showSnackBar(
      context,
      message,
      backgroundColor: Colors.red,
      icon: Icons.error,
      duration: duration ?? const Duration(seconds: 5),
    );
  }

  /// Muestra un mensaje de información con icono de info y color azul
  ///
  /// [context] - Contexto de la aplicación
  /// [message] - Mensaje informativo a mostrar
  /// [duration] - Duración del mensaje (por defecto 3 segundos)
  static void showInfo(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showSnackBar(
      context,
      message,
      backgroundColor: Colors.blue,
      icon: Icons.info,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  /// Muestra un mensaje de advertencia con icono de warning y color naranja
  ///
  /// [context] - Contexto de la aplicación
  /// [message] - Mensaje de advertencia a mostrar
  /// [duration] - Duración del mensaje (por defecto 4 segundos)
  static void showWarning(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showSnackBar(
      context,
      message,
      backgroundColor: Colors.orange,
      icon: Icons.warning,
      duration: duration ?? const Duration(seconds: 4),
    );
  }

  /// Muestra un mensaje de error con sugerencia de recuperación
  ///
  /// Este método es útil para errores que pueden ser recuperables,
  /// proporcionando tanto el mensaje de error como una sugerencia
  /// de cómo solucionarlo.
  ///
  /// [context] - Contexto de la aplicación
  /// [errorMessage] - Mensaje principal del error
  /// [suggestion] - Sugerencia de cómo resolver el error
  /// [duration] - Duración del mensaje (por defecto 8 segundos)
  /// [isRecoverable] - Indica si el error es recuperable (afecta el color)
  static void showErrorWithSuggestion(
    BuildContext context,
    String errorMessage,
    String suggestion, {
    Duration? duration,
    bool isRecoverable = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 8),
            Text(
              suggestion,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
        backgroundColor: isRecoverable ? Colors.orange : Colors.red,
        duration: duration ?? const Duration(seconds: 8),
      ),
    );
  }

  /// Método privado para mostrar SnackBar con configuración común
  ///
  /// [context] - Contexto de la aplicación
  /// [message] - Mensaje a mostrar
  /// [backgroundColor] - Color de fondo del SnackBar
  /// [icon] - Icono opcional a mostrar junto al mensaje
  /// [duration] - Duración del mensaje
  static void _showSnackBar(
    BuildContext context,
    String message, {
    required Color backgroundColor,
    IconData? icon,
    Duration? duration,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }
}
