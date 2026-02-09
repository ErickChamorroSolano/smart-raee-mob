import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:araee/utils/validators.dart';

/// Modelo de gestor con null safety optimizado
class Gestor {
  final String? id;
  final String? nit;
  final String? razonSocial;
  final String? sede;

  const Gestor({this.id, this.nit, this.razonSocial, this.sede});

  /// Crear gestor desde DocumentSnapshot de Firestore
  factory Gestor.fromDocumentSnapshot(
    DocumentSnapshot<Object?> documentSnapshot,
  ) {
    final data = documentSnapshot.data() as Map<String, dynamic>?;
    return Gestor(
      id: documentSnapshot.id,
      nit: data?['nit']?.toString(),
      razonSocial: data?['razonSocial']?.toString(),
      sede: data?['sede']?.toString(),
    );
  }

  /// Crear gestor desde Map de datos
  factory Gestor.fromMap(Map<String, dynamic> data, String id) {
    return Gestor(
      id: id,
      nit: data['nit']?.toString(),
      razonSocial: data['razonSocial']?.toString(),
      sede: data['sede']?.toString(),
    );
  }

  /// Verificar si el gestor tiene un ID válido
  bool get hasValidId => id != null && id!.isNotEmpty;

  /// Verificar si el gestor tiene un NIT válido
  bool get hasValidNit => nit != null && nit!.isNotEmpty;

  /// Verificar si el gestor tiene una razón social válida
  bool get hasValidRazonSocial =>
      razonSocial != null && razonSocial!.isNotEmpty;

  /// Verificar si el gestor tiene una sede válida
  bool get hasValidSede => sede != null && sede!.isNotEmpty;

  /// Obtener NIT de forma segura
  String get safeNit => nit ?? 'Sin NIT';

  /// Obtener razón social de forma segura
  String get safeRazonSocial => razonSocial ?? 'Sin razón social';

  /// Obtener sede de forma segura
  String get safeSede => sede ?? 'Sin sede';

  /// Obtener ID de forma segura
  String get safeId => id ?? 'Sin ID';

  /// Devuelve un mapa de errores de validación por campo
  Map<String, String> validate() {
    final errors = <String, String>{};
    final idError = Validators.id(id, fieldName: 'ID de gestor');
    if (idError != null) errors['id'] = idError;
    final razonError = Validators.required(
      razonSocial,
      fieldName: 'Razón social',
    );
    if (razonError != null) errors['razonSocial'] = razonError;
    final sedeError = Validators.required(sede, fieldName: 'Sede');
    if (sedeError != null) errors['sede'] = sedeError;
    return errors;
  }

  bool get isValid => validate().isEmpty;
  List<String> get validationErrors => validate().values.toList();

  /// Crear una copia del gestor con nuevos valores
  Gestor copyWith({
    String? id,
    String? nit,
    String? razonSocial,
    String? sede,
  }) {
    return Gestor(
      id: id ?? this.id,
      nit: nit ?? this.nit,
      razonSocial: razonSocial ?? this.razonSocial,
      sede: sede ?? this.sede,
    );
  }

  /// Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {'nit': nit, 'razonSocial': razonSocial, 'sede': sede};
  }

  @override
  String toString() {
    return 'Gestor(id: $safeId, razonSocial: $safeRazonSocial, sede: $safeSede)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Gestor && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
