import 'package:flutter_test/flutter_test.dart';
import 'package:araee/utils/validators.dart';

void main() {
  group('Validators - Tests Unitarios', () {
    group('Validación de email', () {
      test('Email válido', () {
        expect(Validators.email('test@example.com'), isNull);
        expect(Validators.email('user.name@domain.co.uk'), isNull);
        expect(Validators.email('test+tag@example.com'), isNull);
      });

      test('Email inválido', () {
        expect(Validators.email(''), isNotNull);
        expect(Validators.email('invalid-email'), isNotNull);
        expect(Validators.email('test@'), isNotNull);
        expect(Validators.email('@example.com'), isNotNull);
        expect(Validators.email('test..test@example.com'), isNotNull);
      });

      test('Email nulo', () {
        expect(Validators.email(null), isNotNull);
      });

      test('Email con campo personalizado', () {
        expect(
          Validators.email('', fieldName: 'Correo electrónico'),
          contains('Correo electrónico'),
        );
      });
    });

    group('Validación de ID', () {
      test('ID válido', () {
        expect(Validators.id('test123'), isNull);
        expect(Validators.id('user-id-123'), isNull);
        expect(Validators.id('123456789'), isNull);
      });

      test('ID inválido', () {
        expect(Validators.id(''), isNotNull);
        expect(Validators.id(null), isNotNull);
        expect(Validators.id('12345'), isNotNull); // Menos de 6 caracteres
      });

      test('ID con campo personalizado', () {
        expect(
          Validators.id('', fieldName: 'Identificador'),
          contains('Identificador'),
        );
      });
    });

    group('Validación de campos requeridos', () {
      test('Campo válido', () {
        expect(Validators.required('test'), isNull);
        expect(Validators.required('123'), isNull);
        expect(Validators.required('texto con espacios'), isNull);
      });

      test('Campo inválido', () {
        expect(Validators.required(''), isNotNull);
        expect(Validators.required(null), isNotNull);
        expect(Validators.required('   '), isNotNull);
      });

      test('Campo con nombre personalizado', () {
        expect(
          Validators.required('', fieldName: 'Nombre'),
          contains('Nombre'),
        );
      });
    });

    group('Validación de longitud mínima', () {
      test('Longitud válida', () {
        expect(Validators.minLength('test', 3), isNull);
        expect(Validators.minLength('test', 4), isNull);
        expect(Validators.minLength('test', 2), isNull);
      });

      test('Longitud inválida', () {
        expect(Validators.minLength('test', 5), isNotNull);
        expect(Validators.minLength('', 1), isNotNull);
        expect(Validators.minLength(null, 1), isNotNull);
      });

      test('Longitud con campo personalizado', () {
        expect(
          Validators.minLength('test', 5, fieldName: 'Contraseña'),
          contains('Contraseña'),
        );
      });
    });
  });
}
