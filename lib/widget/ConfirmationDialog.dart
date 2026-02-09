import 'package:flutter/material.dart';

/// Widget reutilizable para diálogos de confirmación
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final Color? confirmColor;
  final Color? cancelColor;
  final IconData? icon;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.confirmColor,
    this.cancelColor,
    this.icon,
  });

  /// Diálogo de confirmación simple
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    Color? confirmColor,
    Color? cancelColor,
    IconData? icon,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        cancelColor: cancelColor,
        icon: icon,
      ),
    );
  }

  /// Diálogo de confirmación para eliminar
  static Future<bool?> showDelete(
    BuildContext context, {
    required String itemName,
    String? message,
  }) {
    return show(
      context,
      title: 'Confirmar eliminación',
      message: message ?? '¿Está seguro que desea eliminar "$itemName"?',
      confirmText: 'Eliminar',
      cancelText: 'Cancelar',
      confirmColor: Colors.red,
      icon: Icons.delete,
    );
  }

  /// Diálogo de confirmación para guardar
  static Future<bool?> showSave(
    BuildContext context, {
    required String itemName,
    String? message,
  }) {
    return show(
      context,
      title: 'Confirmar guardado',
      message: message ?? '¿Está seguro que desea guardar "$itemName"?',
      confirmText: 'Guardar',
      cancelText: 'Cancelar',
      confirmColor: Colors.green,
      icon: Icons.save,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: confirmColor ?? Theme.of(context).primaryColor),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ],
      ),
      content: Text(message, style: Theme.of(context).textTheme.bodyMedium),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            foregroundColor: cancelColor ?? Colors.grey[600],
          ),
          child: Text(cancelText ?? 'Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor ?? Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmText ?? 'Confirmar'),
        ),
      ],
    );
  }
}
