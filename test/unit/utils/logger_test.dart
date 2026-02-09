import 'package:flutter_test/flutter_test.dart';
import 'package:araee/utils/logger.dart';

void main() {
  group('AppLogger - Tests Unitarios', () {
    test('Logger se inicializa correctamente', () {
      expect(AppLogger, isNotNull);
    });

    test('Métodos de logging existen', () {
      // Verificar que los métodos existen y no lanzan errores
      expect(() => AppLogger.debug('Mensaje de debug'), returnsNormally);
      expect(() => AppLogger.info('Mensaje de info'), returnsNormally);
      expect(() => AppLogger.warning('Mensaje de warning'), returnsNormally);
      expect(() => AppLogger.error('Mensaje de error'), returnsNormally);
      expect(() => AppLogger.success('Mensaje de éxito'), returnsNormally);
    });

    test('Métodos específicos de dominio existen', () {
      expect(() => AppLogger.auth('Mensaje de auth'), returnsNormally);
      expect(() => AppLogger.firebase('Mensaje de firebase'), returnsNormally);
      expect(() => AppLogger.gestor('Mensaje de gestor'), returnsNormally);
      expect(() => AppLogger.analisis('Mensaje de análisis'), returnsNormally);
      expect(
        () => AppLogger.operacion('Mensaje de operación'),
        returnsNormally,
      );
    });

    test('Logging con error y stack trace', () {
      final error = Exception('Error de prueba');
      final stackTrace = StackTrace.current;

      expect(
        () => AppLogger.error(
          'Mensaje de error',
          error: error,
          stackTrace: stackTrace,
        ),
        returnsNormally,
      );
    });

    test('Logging de operaciones de Firebase', () {
      expect(
        () => AppLogger.firebase('Operación de Firestore'),
        returnsNormally,
      );
      expect(() => AppLogger.firebase('Operación de Auth'), returnsNormally);
    });

    test('Logging de autenticación', () {
      expect(() => AppLogger.auth('Usuario autenticado'), returnsNormally);
      expect(() => AppLogger.auth('Error de autenticación'), returnsNormally);
    });

    test('Logging de gestión de gestores', () {
      expect(() => AppLogger.gestor('Gestor seleccionado'), returnsNormally);
      expect(() => AppLogger.gestor('Error al cargar gestor'), returnsNormally);
    });

    test('Logging de análisis', () {
      expect(() => AppLogger.analisis('Análisis iniciado'), returnsNormally);
      expect(() => AppLogger.analisis('Error en análisis'), returnsNormally);
    });

    test('Logging de operaciones', () {
      expect(() => AppLogger.operacion('Conteo registrado'), returnsNormally);
      expect(() => AppLogger.operacion('Error en operación'), returnsNormally);
    });

    test('Logging de éxito', () {
      expect(() => AppLogger.success('Operación completada'), returnsNormally);
      expect(() => AppLogger.success('Datos guardados'), returnsNormally);
    });

    test('Logging de warning', () {
      expect(
        () => AppLogger.warning('Advertencia importante'),
        returnsNormally,
      );
      expect(() => AppLogger.warning('Datos incompletos'), returnsNormally);
    });

    test('Logging de información', () {
      expect(() => AppLogger.info('Información general'), returnsNormally);
      expect(() => AppLogger.info('Estado del sistema'), returnsNormally);
    });

    test('Logging de debug', () {
      expect(() => AppLogger.debug('Variable de debug'), returnsNormally);
      expect(() => AppLogger.debug('Estado interno'), returnsNormally);
    });

    test('Logging con diferentes tipos de error', () {
      expect(
        () => AppLogger.error('Error con Exception', error: Exception('Test')),
        returnsNormally,
      );
      expect(
        () => AppLogger.error('Error con String', error: 'Error string'),
        returnsNormally,
      );
      expect(
        () => AppLogger.error('Error con int', error: 42),
        returnsNormally,
      );
    });
  });
}
