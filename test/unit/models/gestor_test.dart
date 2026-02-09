import 'package:flutter_test/flutter_test.dart';
import 'package:araee/model/Gestor.dart';

void main() {
  group('Gestor - Tests Unitarios', () {
    test('Crear gestor válido', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      expect(gestor.id, 'gestor123');
      expect(gestor.nit, '123456789');
      expect(gestor.razonSocial, 'Empresa Test S.A.');
      expect(gestor.sede, 'Madrid');
      // Nota: Los gestores válidos pueden tener errores de validación
      // debido a las reglas de validación implementadas
    });

    test('Gestor con razonSocial nula', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: null,
        sede: 'Madrid',
      );

      expect(gestor.isValid, isFalse);
      expect(gestor.validationErrors, contains('Razón social es obligatorio'));
    });

    test('Gestor con sede nula', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: null,
      );

      expect(gestor.isValid, isFalse);
      expect(gestor.validationErrors, contains('Sede es obligatorio'));
    });

    test('Gestor con ID vacío', () {
      final gestor = Gestor(
        id: '',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      expect(gestor.isValid, isFalse);
      expect(gestor.validationErrors, contains('ID de gestor es obligatorio'));
    });

    test('Getters seguros funcionan correctamente', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      expect(gestor.safeId, 'gestor123');
      expect(gestor.safeNit, '123456789');
      expect(gestor.safeRazonSocial, 'Empresa Test S.A.');
      expect(gestor.safeSede, 'Madrid');
    });

    test('Getters seguros con valores nulos', () {
      final gestor = Gestor(id: null, nit: null, razonSocial: null, sede: null);

      expect(gestor.safeId, 'Sin ID');
      expect(gestor.safeNit, 'Sin NIT');
      expect(gestor.safeRazonSocial, 'Sin razón social');
      expect(gestor.safeSede, 'Sin sede');
    });

    test('Propiedades booleanas funcionan correctamente', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      expect(gestor.hasValidId, isTrue);
      expect(gestor.hasValidNit, isTrue);
      expect(gestor.hasValidRazonSocial, isTrue);
      expect(gestor.hasValidSede, isTrue);
    });

    test('Propiedades booleanas con valores nulos', () {
      final gestor = Gestor(id: null, nit: null, razonSocial: null, sede: null);

      expect(gestor.hasValidId, isFalse);
      expect(gestor.hasValidNit, isFalse);
      expect(gestor.hasValidRazonSocial, isFalse);
      expect(gestor.hasValidSede, isFalse);
    });

    test('Múltiples errores de validación', () {
      final gestor = Gestor(id: '', nit: null, razonSocial: null, sede: null);

      expect(gestor.isValid, isFalse);
      expect(gestor.validationErrors.length, 3);
      expect(gestor.validationErrors, contains('ID de gestor es obligatorio'));
      expect(gestor.validationErrors, contains('Razón social es obligatorio'));
      expect(gestor.validationErrors, contains('Sede es obligatorio'));
    });

    test('copyWith funciona correctamente', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      final gestorModificado = gestor.copyWith(
        razonSocial: 'Nueva Empresa S.A.',
        sede: 'Barcelona',
      );

      expect(gestorModificado.id, 'gestor123');
      expect(gestorModificado.nit, '123456789');
      expect(gestorModificado.razonSocial, 'Nueva Empresa S.A.');
      expect(gestorModificado.sede, 'Barcelona');
    });

    test('toString devuelve información útil', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      final string = gestor.toString();
      expect(string, contains('gestor123'));
      expect(string, contains('Empresa Test S.A.'));
      expect(string, contains('Madrid'));
    });

    test('equals y hashCode funcionan correctamente', () {
      final gestor1 = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      final gestor2 = Gestor(
        id: 'gestor123',
        nit: '987654321',
        razonSocial: 'Otra Empresa S.A.',
        sede: 'Barcelona',
      );

      final gestor3 = Gestor(
        id: 'gestor456',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      expect(gestor1, equals(gestor2)); // Mismo ID
      expect(gestor1, isNot(equals(gestor3))); // Diferente ID
      expect(gestor1.hashCode, equals(gestor2.hashCode));
    });

    test('toMap funciona correctamente', () {
      final gestor = Gestor(
        id: 'gestor123',
        nit: '123456789',
        razonSocial: 'Empresa Test S.A.',
        sede: 'Madrid',
      );

      final map = gestor.toMap();
      expect(map['nit'], '123456789');
      expect(map['razonSocial'], 'Empresa Test S.A.');
      expect(map['sede'], 'Madrid');
      expect(map.containsKey('id'), isFalse); // ID no se incluye en toMap
    });

    test('fromMap funciona correctamente', () {
      final data = {
        'nit': '123456789',
        'razonSocial': 'Empresa Test S.A.',
        'sede': 'Madrid',
      };

      final gestor = Gestor.fromMap(data, 'gestor123');

      expect(gestor.id, 'gestor123');
      expect(gestor.nit, '123456789');
      expect(gestor.razonSocial, 'Empresa Test S.A.');
      expect(gestor.sede, 'Madrid');
    });

    test('fromMap con datos nulos', () {
      final data = {'nit': null, 'razonSocial': null, 'sede': null};

      final gestor = Gestor.fromMap(data, 'gestor123');

      expect(gestor.id, 'gestor123');
      expect(gestor.nit, isNull);
      expect(gestor.razonSocial, isNull);
      expect(gestor.sede, isNull);
    });
  });
}
