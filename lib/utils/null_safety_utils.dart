import 'package:cloud_firestore/cloud_firestore.dart';

/// Utilidades para manejo seguro de null safety
class NullSafetyUtils {
  /// Obtener valor de forma segura desde un Map
  static String? safeString(Map<String, dynamic>? data, String key) {
    if (data == null) return null;
    final value = data[key];
    return value?.toString();
  }

  /// Obtener valor de forma segura desde un Map con valor por defecto
  static String safeStringWithDefault(
    Map<String, dynamic>? data,
    String key,
    String defaultValue,
  ) {
    return safeString(data, key) ?? defaultValue;
  }

  /// Obtener valor numérico de forma segura desde un Map
  static num? safeNumber(Map<String, dynamic>? data, String key) {
    if (data == null) return null;
    final value = data[key];
    if (value is num) return value;
    if (value is String) {
      return num.tryParse(value);
    }
    return null;
  }

  /// Obtener valor numérico de forma segura desde un Map con valor por defecto
  static num safeNumberWithDefault(
    Map<String, dynamic>? data,
    String key,
    num defaultValue,
  ) {
    return safeNumber(data, key) ?? defaultValue;
  }

  /// Obtener valor booleano de forma segura desde un Map
  static bool? safeBool(Map<String, dynamic>? data, String key) {
    if (data == null) return null;
    final value = data[key];
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
    return null;
  }

  /// Obtener valor booleano de forma segura desde un Map con valor por defecto
  static bool safeBoolWithDefault(
    Map<String, dynamic>? data,
    String key,
    bool defaultValue,
  ) {
    return safeBool(data, key) ?? defaultValue;
  }

  /// Obtener valor de fecha de forma segura desde un Map
  static DateTime? safeDateTime(Map<String, dynamic>? data, String key) {
    if (data == null) return null;
    final value = data[key];
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Verificar si un DocumentSnapshot existe y tiene datos válidos
  static bool isValidDocument(DocumentSnapshot<Object?>? doc) {
    return doc != null && doc.exists;
  }

  /// Obtener datos de forma segura desde un DocumentSnapshot
  static Map<String, dynamic>? safeDocumentData(
    DocumentSnapshot<Object?>? doc,
  ) {
    if (!isValidDocument(doc)) return null;
    return doc!.data() as Map<String, dynamic>?;
  }

  /// Verificar si una lista no es null y no está vacía
  static bool isValidList<T>(List<T>? list) {
    return list != null && list.isNotEmpty;
  }

  /// Obtener primer elemento de forma segura
  static T? safeFirst<T>(List<T>? list) {
    return isValidList(list) ? list!.first : null;
  }

  /// Obtener elemento por índice de forma segura
  static T? safeElementAt<T>(List<T>? list, int index) {
    if (!isValidList(list) || index < 0 || index >= list!.length) {
      return null;
    }
    return list[index];
  }

  /// Verificar si un string no es null y no está vacío
  static bool isValidString(String? str) {
    return str != null && str.trim().isNotEmpty;
  }

  /// Obtener string de forma segura con valor por defecto
  static String safeStringWithFallback(String? str, String fallback) {
    return isValidString(str) ? str! : fallback;
  }

  /// Verificar si un número no es null y es válido
  static bool isValidNumber(num? number) {
    return number != null && !number.isNaN && !number.isInfinite;
  }

  /// Obtener número de forma segura con valor por defecto
  static num safeNumberWithFallback(num? number, num fallback) {
    return isValidNumber(number) ? number! : fallback;
  }

  /// Verificar si un objeto no es null
  static bool isValidObject<T>(T? obj) {
    return obj != null;
  }

  /// Ejecutar función solo si el objeto no es null
  static R? safeExecute<T, R>(T? obj, R Function(T) function) {
    return isValidObject(obj) ? function(obj as T) : null;
  }

  /// Ejecutar función con valor por defecto si el objeto es null
  static R safeExecuteWithFallback<T, R>(
    T? obj,
    R Function(T) function,
    R fallback,
  ) {
    return isValidObject(obj) ? function(obj as T) : fallback;
  }

  /// Validar que todos los valores requeridos no sean null
  static bool validateRequiredFields(
    Map<String, dynamic> data,
    List<String> requiredFields,
  ) {
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        return false;
      }
    }
    return true;
  }

  /// Obtener campos faltantes de una lista de campos requeridos
  static List<String> getMissingFields(
    Map<String, dynamic> data,
    List<String> requiredFields,
  ) {
    final missing = <String>[];
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        missing.add(field);
      }
    }
    return missing;
  }
}
