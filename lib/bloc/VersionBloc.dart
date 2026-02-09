import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:araee/utils/logger.dart';
import 'dart:async';

/// Estados posibles del VersionBloc
enum VersionState {
  initial, // Estado inicial
  loading, // Cargando información de versión
  upToDate, // Versión actualizada
  outdated, // Versión desactualizada
  error, // Error al verificar versión
}

/// Clase que representa el estado actual del VersionBloc
class VersionStateData {
  final VersionState state;
  final String? currentVersion;
  final String? lastVersion;
  final int? currentBuild;
  final int? lastBuild;
  final String? errorMessage;
  final bool isLoading;

  const VersionStateData({
    required this.state,
    this.currentVersion,
    this.lastVersion,
    this.currentBuild,
    this.lastBuild,
    this.errorMessage,
    this.isLoading = false,
  });

  VersionStateData copyWith({
    VersionState? state,
    String? currentVersion,
    String? lastVersion,
    int? currentBuild,
    int? lastBuild,
    String? errorMessage,
    bool? isLoading,
  }) {
    return VersionStateData(
      state: state ?? this.state,
      currentVersion: currentVersion ?? this.currentVersion,
      lastVersion: lastVersion ?? this.lastVersion,
      currentBuild: currentBuild ?? this.currentBuild,
      lastBuild: lastBuild ?? this.lastBuild,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// BLoC para manejar la verificación de versiones de la aplicación
///
/// Este BLoC centraliza toda la lógica de verificación de versiones,
/// comparación de builds y notificaciones de actualizaciones.
/// Utiliza un patrón de estado reactivo para notificar cambios.
class VersionBloc {
  PackageInfo? packageInfo;
  DocumentSnapshot<Map<String, dynamic>>? versionParam;

  /// Stream controller para notificar cambios de estado
  final StreamController<VersionStateData> _stateController =
      StreamController<VersionStateData>.broadcast();

  /// Stream público para escuchar cambios de estado
  Stream<VersionStateData> get stateStream => _stateController.stream;

  /// Estado actual del BLoC
  VersionStateData _currentState = const VersionStateData(
    state: VersionState.initial,
  );

  /// Getter para el estado actual
  VersionStateData get currentState => _currentState;

  /// Obtiene el número de build actual de la aplicación
  ///
  /// Retorna el número de build como entero
  Future<int> getCurrentBuild() async {
    try {
      packageInfo ??= await PackageInfo.fromPlatform();
      final buildNumber = int.tryParse(packageInfo!.buildNumber) ?? 0;
      AppLogger.debug("Build actual obtenido: $buildNumber");
      return buildNumber;
    } catch (e) {
      AppLogger.error("Error obteniendo build actual: $e");
      return 0;
    }
  }

  /// Obtiene la versión actual de la aplicación
  ///
  /// Retorna la versión como string (ej: "1.0.0")
  Future<String> getCurrentVersion() async {
    try {
      packageInfo ??= await PackageInfo.fromPlatform();
      final version = packageInfo!.version;
      AppLogger.debug("Versión actual obtenida: $version");
      return version;
    } catch (e) {
      AppLogger.error("Error obteniendo versión actual: $e");
      return "0.0.0";
    }
  }

  /// Obtiene la última versión disponible desde Firestore
  ///
  /// Retorna la versión más reciente como string
  Future<String> getLastVersion() async {
    try {
      AppLogger.info("Consultando versión desde Firestore...");

      if (versionParam == null) {
        versionParam = await FirebaseFirestore.instance
            .collection("parametros")
            .doc("version")
            .get();
        AppLogger.success(
          "Documento de versión obtenido: ${versionParam!.data()}",
        );
      }

      final version = versionParam!.data()?["version"] ?? '';
      AppLogger.info("Versión obtenida desde Firestore: $version");
      return version;
    } catch (error) {
      AppLogger.error("Error consultando versión desde Firestore: $error");
      return '';
    }
  }

  /// Obtiene el último número de build disponible desde Firestore
  ///
  /// Retorna el número de build más reciente como entero
  Future<int> getLastBuild() async {
    try {
      versionParam ??= await FirebaseFirestore.instance
          .collection("parametros")
          .doc("version")
          .get();

      final buildNumber = versionParam!.data()?["buildNumber"] ?? 0;
      AppLogger.debug("Build más reciente obtenido: $buildNumber");
      return buildNumber;
    } catch (e) {
      AppLogger.error("Error obteniendo build más reciente: $e");
      return 0;
    }
  }

  /// Actualiza el estado y notifica a los listeners
  void _updateState(VersionStateData newState) {
    _currentState = newState;
    _stateController.add(newState);
    AppLogger.debug("VersionBloc: Estado actualizado a ${newState.state}");
  }

  /// Verifica si la versión actual está actualizada
  ///
  /// Compara la versión actual con la última disponible y actualiza
  /// el estado del BLoC. También muestra notificaciones si es necesario.
  Future<void> verifyVersion() async {
    try {
      AppLogger.info("Iniciando verificación de versión...");

      _updateState(
        VersionStateData(state: VersionState.loading, isLoading: true),
      );

      // Obtener información de versiones
      final currentVersion = await getCurrentVersion();
      final lastVersion = await getLastVersion();
      final currentBuild = await getCurrentBuild();
      final lastBuild = await getLastBuild();

      AppLogger.info("Versión actual: $currentVersion (build: $currentBuild)");
      AppLogger.info(
        "Última versión disponible: $lastVersion (build: $lastBuild)",
      );

      // Comparar builds
      if (currentBuild < lastBuild) {
        AppLogger.warning("Versión desactualizada detectada");

        _updateState(
          VersionStateData(
            state: VersionState.outdated,
            currentVersion: currentVersion,
            lastVersion: lastVersion,
            currentBuild: currentBuild,
            lastBuild: lastBuild,
            isLoading: false,
          ),
        );

        // Mostrar notificación de versión desactualizada
        // Nota: No podemos mostrar ToastWidget aquí porque no tenemos BuildContext
        // La notificación se manejará en la UI que llame a este método
        AppLogger.warning(
          "Versión desactualizada: $currentVersion vs $lastVersion (builds: $currentBuild vs $lastBuild)",
        );
      } else {
        AppLogger.success(
          "Se ha verificado la versión $currentVersion vs $lastVersion y todo marcha bien",
        );

        _updateState(
          VersionStateData(
            state: VersionState.upToDate,
            currentVersion: currentVersion,
            lastVersion: lastVersion,
            currentBuild: currentBuild,
            lastBuild: lastBuild,
            isLoading: false,
          ),
        );
      }
    } catch (e) {
      AppLogger.error("Error verificando versión: $e");

      _updateState(
        VersionStateData(
          state: VersionState.error,
          errorMessage: "Error verificando versión: $e",
          isLoading: false,
        ),
      );
    }
  }

  /// Verifica la versión de forma silenciosa (sin notificaciones)
  ///
  /// Útil para verificaciones automáticas en background
  Future<bool> isVersionUpToDate() async {
    try {
      final currentBuild = await getCurrentBuild();
      final lastBuild = await getLastBuild();

      final isUpToDate = currentBuild >= lastBuild;
      AppLogger.debug(
        "Verificación silenciosa: versión ${isUpToDate ? 'actualizada' : 'desactualizada'}",
      );

      return isUpToDate;
    } catch (e) {
      AppLogger.error("Error en verificación silenciosa: $e");
      return true; // En caso de error, asumir que está actualizada
    }
  }

  /// Libera los recursos del BLoC
  void dispose() {
    _stateController.close();
  }
}
