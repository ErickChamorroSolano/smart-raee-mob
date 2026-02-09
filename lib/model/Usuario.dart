import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:araee/utils/validators.dart';

/// Modelo de usuario con null safety optimizado
class Usuario {
  final String id;
  final String? email;
  final String? rol;
  final bool? ppmBr;
  final DocumentSnapshot<Object?>? gestor;

  const Usuario({
    required this.id,
    this.email,
    this.rol,
    this.gestor,
    this.ppmBr,
  });

  /// Crear usuario desde DocumentSnapshot de Firestore
  factory Usuario.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Usuario(
      id: doc.id,
      email: data?['email']?.toString(),
      rol: data?['rol']?.toString(),
      ppmBr: data?['ppmBr'] as bool?,
      gestor: null, // Se debe asignar por separado
    );
  }

  /// Crear usuario desde Firebase User
  factory Usuario.fromFirebaseUser(User user) {
    return Usuario(
      id: user.uid,
      email: user.email,
      rol: null, // Se debe obtener desde claims o Firestore
      gestor: null,
      ppmBr: null,
    );
  }

  /// Verificar si el usuario tiene un email válido
  bool get hasValidEmail => email != null && email!.isNotEmpty;

  /// Verificar si el usuario tiene un rol válido
  bool get hasValidRole => rol != null && rol!.isNotEmpty;

  /// Verificar si el usuario tiene un gestor asignado
  bool get hasGestor => gestor != null && gestor!.exists;

  /// Verificar si el usuario es analista
  bool get isAnalista => rol == 'ANALISTA';

  /// Verificar si el usuario es operador
  bool get isOperador => rol == 'OPERADOR';

  /// Obtener email de forma segura
  String get safeEmail => email ?? 'Sin email';

  /// Obtener rol de forma segura
  String get safeRole => rol ?? 'Sin rol';

  /// Obtener nombre del gestor de forma segura
  String get safeGestorName {
    if (gestor == null || !gestor!.exists) return 'Sin gestor';

    final gestorData = gestor!.data() as Map<String, dynamic>?;
    return gestorData?['razonSocial']?.toString() ?? 'Gestor sin nombre';
  }

  /// Obtener ID del gestor de forma segura
  String? get safeGestorId {
    if (gestor == null || !gestor!.exists) return null;
    return gestor!.id;
  }

  /// Crear una copia del usuario con nuevos valores
  Usuario copyWith({
    String? id,
    String? email,
    String? rol,
    bool? ppmBr,
    DocumentSnapshot<Object?>? gestor,
  }) {
    return Usuario(
      id: id ?? this.id,
      email: email ?? this.email,
      rol: rol ?? this.rol,
      ppmBr: ppmBr ?? this.ppmBr,
      gestor: gestor ?? this.gestor,
    );
  }

  /// Devuelve un mapa de errores de validación por campo
  Map<String, String> validate() {
    final errors = <String, String>{};
    final idError = Validators.id(id, fieldName: 'ID de usuario');
    if (idError != null) errors['id'] = idError;
    final emailError = Validators.email(email, fieldName: 'Email');
    if (emailError != null) errors['email'] = emailError;
    final rolError = Validators.required(rol, fieldName: 'Rol');
    if (rolError != null) errors['rol'] = rolError;
    // gestor puede ser null, pero si existe debe tener id válido
    if (gestor != null && (gestor!.id.isEmpty)) {
      errors['gestor'] = 'Gestor inválido';
    }
    return errors;
  }

  bool get isValid => validate().isEmpty;
  List<String> get validationErrors => validate().values.toList();

  @override
  String toString() {
    return 'Usuario(id: $id, email: $safeEmail, rol: $safeRole, hasGestor: $hasGestor)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Usuario && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
