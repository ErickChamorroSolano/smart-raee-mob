import 'package:flutter/material.dart';
import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/utils/logger.dart';
import 'package:araee/widget/LoadingWidget.dart';
import 'package:araee/widget/ToastWidget.dart';

/// Widget que escucha los cambios de estado del SecurityBloc
/// y muestra la UI apropiada según el estado actual
class SecurityStateWidget extends StatelessWidget {
  final SecurityBloc securityBloc;
  final Widget Function(Usuario usuario) authenticatedBuilder;
  final Widget? unauthenticatedBuilder;
  final Widget? errorBuilder;
  final Widget? loadingBuilder;

  const SecurityStateWidget({
    super.key,
    required this.securityBloc,
    required this.authenticatedBuilder,
    this.unauthenticatedBuilder,
    this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SecurityStateData>(
      stream: securityBloc.stateStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          AppLogger.error("Error en SecurityStateWidget: ${snapshot.error}");
          return errorBuilder ??
              _buildDefaultError(context, snapshot.error.toString());
        }

        if (!snapshot.hasData) {
          return loadingBuilder ?? const LoadingWidget(message: "Cargando...");
        }

        final stateData = snapshot.data!;

        switch (stateData.state) {
          case SecurityState.initial:
          case SecurityState.loading:
            return loadingBuilder ??
                LoadingWidget.withSpinKit(
                  message: "Verificando autenticación...",
                );

          case SecurityState.authenticated:
            if (stateData.usuario != null) {
              return authenticatedBuilder(stateData.usuario!);
            } else {
              return errorBuilder ??
                  _buildDefaultError(
                    context,
                    "Usuario autenticado pero datos no disponibles",
                  );
            }

          case SecurityState.unauthenticated:
            return unauthenticatedBuilder ??
                _buildDefaultUnauthenticated(context);

          case SecurityState.error:
            // Mostrar error como toast y retornar UI de error
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (stateData.errorMessage != null) {
                ToastWidget.showError(context, stateData.errorMessage!);
              }
            });
            return errorBuilder ??
                _buildDefaultError(
                  context,
                  stateData.errorMessage ?? "Error desconocido",
                );
        }
      },
    );
  }

  /// Widget por defecto para estado no autenticado
  Widget _buildDefaultUnauthenticated(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "No autenticado",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              "Debe iniciar sesión para continuar",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget por defecto para estado de error
  Widget _buildDefaultError(BuildContext context, String errorMessage) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              "Error de autenticación",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Intentar obtener usuario nuevamente
                securityBloc.getUser();
              },
              child: const Text("Reintentar"),
            ),
          ],
        ),
      ),
    );
  }
}
