/// Utilidades de validación para formularios y modelos
class Validators {
  static String? required(String? value, {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null;
  }

  static String? email(String? value, {String fieldName = 'Email'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    final emailRegex = RegExp(r'^[\w-.]+@[\w-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingrese un $fieldName válido';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int min, {
    String fieldName = 'Este campo',
  }) {
    if (value == null || value.length < min) {
      return '$fieldName debe tener al menos $min caracteres';
    }
    return null;
  }

  static String? id(String? value, {String fieldName = 'ID'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    if (value.length < 6) {
      return '$fieldName debe tener al menos 6 caracteres';
    }
    return null;
  }
}
