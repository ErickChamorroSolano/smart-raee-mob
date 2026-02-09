import 'package:flutter/material.dart';

/// Widget que actúa como límite de errores para capturar errores del framework
/// y evitar que crasheen la aplicación
class ErrorBoundaryWidget extends StatefulWidget {
  final Widget child;
  final Widget? fallback;

  const ErrorBoundaryWidget({super.key, required this.child, this.fallback});

  @override
  State<ErrorBoundaryWidget> createState() => _ErrorBoundaryWidgetState();
}

class _ErrorBoundaryWidgetState extends State<ErrorBoundaryWidget> {
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Configurar manejo de errores específicos para este widget
    _setupErrorHandling();
  }

  void _setupErrorHandling() {
    // Capturar errores específicos del framework
    FlutterError.onError = (FlutterErrorDetails details) {
      // Filtrar errores específicos de MouseTracker que son benignos
      if (details.exception.toString().contains('MouseTracker') ||
          details.exception.toString().contains('PointerAddedEvent') ||
          details.exception.toString().contains('PointerRemovedEvent')) {
        print('🚨 MOUSE TRACKER ERROR (BENIGNO): ${details.exception}');
        return; // No hacer nada, estos errores son benignos
      }

      // Para otros errores, mostrar en logs pero no crashear
      print('🚨 FLUTTER ERROR: ${details.exception}');
      print('📍 Stack trace: ${details.stack}');

      // Solo mostrar fallback si es un error crítico
      if (mounted && !_hasError) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Error interno de la aplicación';
        });
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return widget.fallback ??
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'Error interno',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Ha ocurrido un error inesperado',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
    }

    return widget.child;
  }
}
