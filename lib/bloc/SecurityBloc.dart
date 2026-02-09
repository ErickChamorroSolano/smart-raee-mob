import 'package:araee/main.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/utils/error_handler.dart';
import 'package:araee/utils/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

/// Estados posibles del SecurityBloc
enum SecurityState {
  initial, // Estado inicial
  loading, // Cargando
  authenticated, // Autenticado exitosamente
  unauthenticated, // No autenticado
  error, // Error
}

/// Clase que representa el estado actual del SecurityBloc
class SecurityStateData {
  final SecurityState state;
  final Usuario? usuario;
  final String? errorMessage;
  final bool isLoading;

  const SecurityStateData({
    required this.state,
    this.usuario,
    this.errorMessage,
    this.isLoading = false,
  });

  SecurityStateData copyWith({
    SecurityState? state,
    Usuario? usuario,
    String? errorMessage,
    bool? isLoading,
  }) {
    return SecurityStateData(
      state: state ?? this.state,
      usuario: usuario ?? this.usuario,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// BLoC para manejar la autenticación y seguridad de la aplicación
///
/// Este BLoC centraliza toda la lógica de autenticación, gestión de usuarios
/// y manejo de estados de seguridad. Utiliza un patrón de estado reactivo
/// para notificar cambios a los widgets que lo escuchan.
class SecurityBloc {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream controller para notificar cambios de estado
  final StreamController<SecurityStateData> _stateController =
      StreamController<SecurityStateData>.broadcast();

  /// Stream público para escuchar cambios de estado
  Stream<SecurityStateData> get stateStream => _stateController.stream;

  /// Estado actual del BLoC
  SecurityStateData _currentState = const SecurityStateData(
    state: SecurityState.initial,
  );

  /// Getter para el estado actual
  SecurityStateData get currentState => _currentState;

  /// Usuario actual (mantenido por compatibilidad)
  Usuario? get usuario => _currentState.usuario;

  /// Constructor que inicializa el stream de autenticación
  SecurityBloc() {
    _initializeAuthStream();
  }

  /// Inicializa el stream de autenticación de Firebase
  void _initializeAuthStream() {
    _auth.authStateChanges().listen((User? user) async {
      AppLogger.auth(
        "Cambio en estado de autenticación: ${user?.email ?? 'null'}",
      );
      AppLogger.auth("UID del usuario: ${user?.uid ?? 'null'}");

      if (user == null) {
        AppLogger.auth(
          "Usuario es null, actualizando estado a unauthenticated",
        );
        _updateState(
          const SecurityStateData(state: SecurityState.unauthenticated),
        );
      } else {
        AppLogger.auth("Usuario autenticado, obteniendo datos...");
        _updateState(
          SecurityStateData(state: SecurityState.loading, isLoading: true),
        );

        try {
          final usuario = await _getUser(user);
          AppLogger.auth(
            "Usuario obtenido exitosamente, actualizando estado a authenticated",
          );
          _updateState(
            SecurityStateData(
              state: SecurityState.authenticated,
              usuario: usuario,
              isLoading: false,
            ),
          );
        } catch (e) {
          AppLogger.error("Error obteniendo usuario en auth stream: $e");
          _updateState(
            SecurityStateData(
              state: SecurityState.error,
              errorMessage: ErrorHandler.getErrorMessage(e),
              isLoading: false,
            ),
          );
        }
      }
    });
  }

  /// Actualiza el estado y notifica a los listeners
  void _updateState(SecurityStateData newState) {
    _currentState = newState;
    _stateController.add(newState);
    AppLogger.debug("SecurityBloc: Estado actualizado a ${newState.state}");
  }

  /// Realiza el login del usuario
  ///
  /// [username] - Email del usuario
  /// [password] - Contraseña del usuario
  /// Retorna el usuario autenticado o null si falla
  Future<Usuario?> login(String username, String password) async {
    try {
      AppLogger.auth("Iniciando login para: $username");

      _updateState(
        SecurityStateData(state: SecurityState.loading, isLoading: true),
      );

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: username,
        password: password,
      );

      if (userCredential.user != null) {
        AppLogger.success(
          "Autenticación exitosa, obteniendo datos del usuario...",
        );
        AppLogger.auth(
          "UID del usuario autenticado: ${userCredential.user!.uid}",
        );

        final usuario = await _getUser(userCredential.user!);
        AppLogger.success("Usuario obtenido del login: ${usuario.safeEmail}");

        _updateState(
          SecurityStateData(
            state: SecurityState.authenticated,
            usuario: usuario,
            isLoading: false,
          ),
        );

        AppLogger.auth("Estado actualizado a authenticated después del login");
        return usuario;
      }

      AppLogger.error(
        "No se pudo obtener el usuario después de la autenticación",
      );
      _updateState(
        SecurityStateData(
          state: SecurityState.error,
          errorMessage:
              "No se pudo obtener el usuario después de la autenticación",
          isLoading: false,
        ),
      );

      return null;
    } catch (e) {
      AppLogger.error("Error en login: $e");
      _updateState(
        SecurityStateData(
          state: SecurityState.error,
          errorMessage: ErrorHandler.getErrorMessage(e),
          isLoading: false,
        ),
      );
      throw AuthException(ErrorHandler.getErrorMessage(e), originalError: e);
    }
  }

  /// Actualiza la contraseña del usuario actual
  Future<void> updatePassword(String newPassword) async {
    try {
      AppLogger.auth("Actualizando contraseña...");

      User? firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        await firebaseUser.updatePassword(newPassword);
        AppLogger.success("Contraseña actualizada exitosamente");
      } else {
        throw AuthException("No hay usuario autenticado");
      }
    } catch (e) {
      AppLogger.error("Error actualizando contraseña: $e");
      throw AuthException(ErrorHandler.getErrorMessage(e), originalError: e);
    }
  }

  /// Obtiene el valor de ppmBr del usuario actual
  Future<bool> getPpmBr() async {
    try {
      User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return false;

      final userBr = await FirebaseFirestore.instance
          .collection("usuario")
          .doc(firebaseUser.uid)
          .get();

      final ppmBr = userBr.data()?['ppmBr'] ?? false;
      return ppmBr;
    } catch (e) {
      AppLogger.error("Error obteniendo ppmBr: $e");
      return false;
    }
  }

  /// Obtiene el usuario actual
  Future<Usuario?> getUser() async {
    try {
      AppLogger.debug(
        "SecurityBloc.getUser() - Iniciando obtención de usuario",
      );

      // Si ya tenemos un usuario en memoria y está autenticado, retornarlo
      if (_currentState.usuario != null &&
          _currentState.state == SecurityState.authenticated) {
        AppLogger.debug(
          "Usuario ya en memoria: ${_currentState.usuario!.email}",
        );
        return _currentState.usuario;
      }

      // Si no hay usuario en memoria, intentar obtenerlo del usuario actual de Firebase
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        AppLogger.auth("Usuario de Firebase encontrado: ${currentUser.email}");

        _updateState(
          SecurityStateData(state: SecurityState.loading, isLoading: true),
        );

        try {
          final usuario = await _getUser(currentUser);
          _updateState(
            SecurityStateData(
              state: SecurityState.authenticated,
              usuario: usuario,
              isLoading: false,
            ),
          );
          return usuario;
        } catch (e) {
          AppLogger.error("Error obteniendo usuario: $e");
          _updateState(
            SecurityStateData(
              state: SecurityState.error,
              errorMessage: ErrorHandler.getErrorMessage(e),
              isLoading: false,
            ),
          );
          return null;
        }
      } else {
        AppLogger.warning("No hay usuario de Firebase autenticado");
        _updateState(
          const SecurityStateData(state: SecurityState.unauthenticated),
        );
        return null;
      }
    } catch (e) {
      AppLogger.error("Error en SecurityBloc.getUser(): $e");
      _updateState(
        SecurityStateData(
          state: SecurityState.error,
          errorMessage: ErrorHandler.getErrorMessage(e),
          isLoading: false,
        ),
      );
      return null;
    }
  }

  /// Método privado para obtener y crear el objeto Usuario
  Future<Usuario> _getUser(User firebaseUser) async {
    try {
      AppLogger.auth(
        "Obteniendo token y claims para usuario: ${firebaseUser.email}",
      );

      IdTokenResult idTokenResult = await firebaseUser.getIdTokenResult();
      AppLogger.success("Token obtenido exitosamente");

      if (idTokenResult.claims != null &&
          idTokenResult.claims!["fcmKey"] != fcmKey) {
        idTokenResult.claims!["fcmKey"] = fcmKey;
      }

      AppLogger.firebase("Actualizando FCM key en Firestore...");
      await FirebaseFirestore.instance
          .collection("usuario")
          .doc(firebaseUser.uid)
          .set({"fcmKey": fcmKey}, SetOptions(merge: true));

      // Obtener el documento del usuario para verificar si tiene gestor asignado
      AppLogger.debug("Obteniendo datos del usuario desde Firestore...");
      DocumentSnapshot<Map<String, dynamic>> userDoc = await FirebaseFirestore
          .instance
          .collection("usuario")
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        AppLogger.error("Documento de usuario no encontrado en Firestore");
        throw FirestoreException(
          "Documento de usuario no encontrado en Firestore",
          code: "user-not-found",
          originalError: "User document does not exist in Firestore",
        );
      }

      AppLogger.success("Documento de usuario encontrado en Firestore");

      DocumentSnapshot<Map<String, dynamic>>? gestor;

      // Primero verificar si hay gestor en los claims
      if (idTokenResult.claims != null &&
          idTokenResult.claims!.containsKey("gestor") &&
          (idTokenResult.claims!["gestor"] as String?)?.isNotEmpty == true) {
        AppLogger.gestor(
          "Obteniendo gestor desde claims: ${idTokenResult.claims!["gestor"]}",
        );
        try {
          gestor = await FirebaseFirestore.instance
              .collection("gestor")
              .doc(idTokenResult.claims!["gestor"])
              .get();
          AppLogger.success("Gestor obtenido desde claims");
        } catch (e) {
          AppLogger.warning("Error obteniendo gestor desde claims: $e");
        }
      }
      // Si no hay gestor en claims, verificar en el documento del usuario
      else if (userDoc.exists &&
          userDoc.data()?.containsKey("gestor") == true) {
        String? gestorId = userDoc.data()!["gestor"];
        if (gestorId != null && gestorId.isNotEmpty) {
          AppLogger.gestor(
            "Obteniendo gestor desde documento de usuario: $gestorId",
          );
          try {
            gestor = await FirebaseFirestore.instance
                .collection("gestor")
                .doc(gestorId)
                .get();
            AppLogger.success("Gestor obtenido desde documento de usuario");
          } catch (e) {
            AppLogger.warning("Error obteniendo gestor desde documento: $e");
          }
        }
      }

      String? rol = idTokenResult.claims != null
          ? idTokenResult.claims!["rol"] as String?
          : null;

      if (rol == null) {
        AppLogger.warning(
          "No se encontró rol en claims, buscando en documento de usuario",
        );
        rol = userDoc.data()?['rol'] as String?;
      }

      if (rol == null) {
        AppLogger.error("No se pudo determinar el rol del usuario");
        throw ValidationException(
          "No se pudo determinar el rol del usuario",
          code: "role-not-found",
          originalError: "User role could not be determined",
        );
      }

      AppLogger.auth("Creando objeto Usuario con rol: $rol");
      final usuario = Usuario(
        id: firebaseUser.uid,
        email: firebaseUser.email,
        rol: rol,
        ppmBr: idTokenResult.claims != null
            ? idTokenResult.claims!["ppmBr"]
            : null,
        gestor: gestor,
      );

      // Validar que el usuario creado es válido
      if (!usuario.isValid) {
        final errors = usuario.validationErrors;
        AppLogger.error("Usuario creado con errores de validación: $errors");
        throw ValidationException(
          "Usuario creado con datos inválidos: ${errors.join(', ')}",
          code: "invalid-user-data",
          originalError: errors,
        );
      }

      AppLogger.success(
        "Usuario creado exitosamente: ${usuario.safeEmail} (${usuario.safeRole})",
      );
      return usuario;
    } catch (e) {
      AppLogger.error("Error obteniendo datos del usuario: $e");
      if (e is AppException) {
        rethrow;
      }
      throw AppException(ErrorHandler.getErrorMessage(e), originalError: e);
    }
  }

  /// Realiza el logout del usuario
  Future<Usuario?> logout() async {
    try {
      AppLogger.auth("Realizando logout...");

      await _auth.signOut();

      _updateState(
        const SecurityStateData(state: SecurityState.unauthenticated),
      );

      AppLogger.success("Logout realizado exitosamente");
      return null;
    } catch (e) {
      AppLogger.error("Error en logout: $e");
      throw AuthException(ErrorHandler.getErrorMessage(e), originalError: e);
    }
  }

  /// Actualiza el gestor del usuario local
  Future<void> updateUserGestor(
    DocumentSnapshot<Map<String, dynamic>> gestor,
  ) async {
    try {
      AppLogger.gestor("Actualizando gestor del usuario: ${gestor.id}");

      if (_currentState.usuario != null) {
        // Crear una nueva instancia del usuario con el gestor actualizado
        final updatedUsuario = _currentState.usuario!.copyWith(gestor: gestor);

        _updateState(
          SecurityStateData(
            state: SecurityState.authenticated,
            usuario: updatedUsuario,
            isLoading: false,
          ),
        );

        AppLogger.success("Gestor actualizado en usuario local");

        // Forzar la actualización de claims en Firebase Auth
        User? currentUser = _auth.currentUser;
        if (currentUser != null) {
          // Forzar refresh del token para incluir el nuevo gestor
          await currentUser.getIdToken(true);
          AppLogger.success("Claims de Firebase Auth actualizados");
        }
      } else {
        AppLogger.warning("No hay usuario en memoria para actualizar gestor");
        throw ValidationException(
          "No hay usuario en memoria para actualizar gestor",
          code: "user-not-in-memory",
        );
      }
    } catch (e) {
      AppLogger.error("Error actualizando gestor: $e");
      if (e is AppException) {
        rethrow;
      }
      throw AppException(ErrorHandler.getErrorMessage(e), originalError: e);
    }
  }

  /// Libera los recursos del BLoC
  void dispose() {
    _stateController.close();
  }
}
