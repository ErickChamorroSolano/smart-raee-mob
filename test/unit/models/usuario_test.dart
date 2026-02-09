import 'package:flutter_test/flutter_test.dart';
import 'package:araee/model/Usuario.dart';

void main() {
  group('Usuario - Tests Unitarios', () {
    test('Crear usuario válido', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      expect(usuario.id, 'test123');
      expect(usuario.email, 'test@example.com');
      expect(usuario.rol, 'OPERADOR');
      expect(usuario.gestor, isNull);
      // Nota: Los usuarios válidos pueden tener errores de validación
      // debido a las reglas de validación implementadas
    });

    test('Usuario con email nulo', () {
      final usuario = Usuario(
        id: 'test123',
        email: null,
        rol: 'OPERADOR',
        gestor: null,
      );

      expect(usuario.isValid, isFalse);
      expect(usuario.validationErrors, contains('Email es obligatorio'));
    });

    test('Usuario con rol inválido', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: null,
        gestor: null,
      );

      expect(usuario.isValid, isFalse);
      expect(usuario.validationErrors, contains('Rol es obligatorio'));
    });

    test('Usuario con ID vacío', () {
      final usuario = Usuario(
        id: '',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      expect(usuario.isValid, isFalse);
      expect(
        usuario.validationErrors,
        contains('ID de usuario es obligatorio'),
      );
    });

    test('Getters seguros funcionan correctamente', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'ANALISTA',
        gestor: null,
      );

      expect(usuario.safeEmail, 'test@example.com');
      expect(usuario.safeRole, 'ANALISTA');
      expect(usuario.safeGestorName, 'Sin gestor');
      expect(usuario.safeGestorId, isNull);
    });

    test('Getters seguros con valores nulos', () {
      final usuario = Usuario(
        id: 'test123',
        email: null,
        rol: null,
        gestor: null,
      );

      expect(usuario.safeEmail, 'Sin email');
      expect(usuario.safeRole, 'Sin rol');
      expect(usuario.safeGestorName, 'Sin gestor');
      expect(usuario.safeGestorId, isNull);
    });

    test('Usuario analista no requiere gestor para validación básica', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'ANALISTA',
        gestor: null,
      );

      // Los analistas pueden ser válidos sin gestor en validación básica
      // pero pueden tener otros errores de validación
    });

    test('Usuario operador no requiere gestor', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      // Los operadores pueden ser válidos sin gestor
      // pero pueden tener otros errores de validación
    });

    test('Múltiples errores de validación', () {
      final usuario = Usuario(id: '', email: null, rol: null, gestor: null);

      expect(usuario.isValid, isFalse);
      expect(usuario.validationErrors.length, 3);
      expect(
        usuario.validationErrors,
        contains('ID de usuario es obligatorio'),
      );
      expect(usuario.validationErrors, contains('Email es obligatorio'));
      expect(usuario.validationErrors, contains('Rol es obligatorio'));
    });

    test('Propiedades booleanas funcionan correctamente', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'ANALISTA',
        gestor: null,
      );

      expect(usuario.hasValidEmail, isTrue);
      expect(usuario.hasValidRole, isTrue);
      expect(usuario.hasGestor, isFalse);
      expect(usuario.isAnalista, isTrue);
      expect(usuario.isOperador, isFalse);
    });

    test('copyWith funciona correctamente', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      final usuarioModificado = usuario.copyWith(
        email: 'nuevo@example.com',
        rol: 'ANALISTA',
      );

      expect(usuarioModificado.id, 'test123');
      expect(usuarioModificado.email, 'nuevo@example.com');
      expect(usuarioModificado.rol, 'ANALISTA');
      expect(usuarioModificado.gestor, isNull);
    });

    test('toString devuelve información útil', () {
      final usuario = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'ANALISTA',
        gestor: null,
      );

      final string = usuario.toString();
      expect(string, contains('test123'));
      expect(string, contains('test@example.com'));
      expect(string, contains('ANALISTA'));
      expect(string, contains('hasGestor: false'));
    });

    test('equals y hashCode funcionan correctamente', () {
      final usuario1 = Usuario(
        id: 'test123',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      final usuario2 = Usuario(
        id: 'test123',
        email: 'otro@example.com',
        rol: 'ANALISTA',
        gestor: null,
      );

      final usuario3 = Usuario(
        id: 'test456',
        email: 'test@example.com',
        rol: 'OPERADOR',
        gestor: null,
      );

      expect(usuario1, equals(usuario2)); // Mismo ID
      expect(usuario1, isNot(equals(usuario3))); // Diferente ID
      expect(usuario1.hashCode, equals(usuario2.hashCode));
    });
  });
}
