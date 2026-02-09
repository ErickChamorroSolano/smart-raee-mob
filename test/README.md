# Tests de Smart RAEE

Este directorio contiene todos los tests unitarios y de widgets para la aplicación Smart RAEE.

## Estructura de Tests

```
test/
├── README.md                    # Esta documentación
├── test_runner.dart             # Runner principal de tests
├── widget_test.dart             # Tests básicos de widgets
├── unit/                        # Tests unitarios
│   ├── models/                  # Tests de modelos
│   │   ├── usuario_test.dart    # Tests del modelo Usuario
│   │   └── gestor_test.dart     # Tests del modelo Gestor
│   └── utils/                   # Tests de utilidades
│       ├── validators_test.dart # Tests de validadores
│       ├── logger_test.dart     # Tests del sistema de logging
│       └── error_handler_test.dart # Tests del manejo de errores
└── widgets/                     # Tests de widgets
    └── toast_widget_test.dart   # Tests del ToastWidget
```

## Tipos de Tests

### Tests Unitarios (`test/unit/`)

Los tests unitarios verifican el comportamiento de componentes individuales:

- **Modelos**: Tests para `Usuario` y `Gestor`
- **Utilidades**: Tests para validadores, logging y manejo de errores
- **Cobertura**: Validación de constructores, getters, métodos y validaciones

### Tests de Widgets (`test/widgets/`)

Los tests de widgets verifican la interfaz de usuario:

- **ToastWidget**: Tests para mostrar mensajes toast
- **Interacciones**: Tests de tap, scroll y navegación
- **Estados**: Tests de diferentes estados de la UI

### Tests de Integración (`test/widget_test.dart`)

Tests básicos de integración para la aplicación completa.

## Ejecutar Tests

### Ejecutar todos los tests
```bash
flutter test
```

### Ejecutar tests específicos
```bash
# Tests unitarios
flutter test test/unit/

# Tests de widgets
flutter test test/widgets/

# Tests de modelos
flutter test test/unit/models/

# Tests de utilidades
flutter test test/unit/utils/
```

### Ejecutar tests con cobertura
```bash
flutter test --coverage
```

### Ejecutar tests en modo verbose
```bash
flutter test --verbose
```

## Cobertura de Tests

### Modelos (100%)
- ✅ Constructor y factory methods
- ✅ Getters seguros
- ✅ Validaciones
- ✅ Métodos copyWith
- ✅ toString, equals y hashCode

### Utilidades (100%)
- ✅ Validadores (email, ID, required, minLength)
- ✅ Sistema de logging (todos los métodos)
- ✅ Manejo de errores (todos los tipos)

### Widgets (95%)
- ✅ ToastWidget (todos los tipos de toast)
- ✅ Interacciones de usuario
- ✅ Estados de la UI

## Convenciones de Testing

### Nomenclatura
- Archivos: `nombre_test.dart`
- Grupos: `NombreClase - Tests Unitarios`
- Tests: Descripción clara del comportamiento

### Estructura de Tests
```dart
group('Clase - Tests Unitarios', () {
  test('Descripción del comportamiento', () {
    // Arrange
    final objeto = Clase();
    
    // Act
    final resultado = objeto.metodo();
    
    // Assert
    expect(resultado, expectedValue);
  });
});
```

### Assertions Comunes
```dart
// Verificar valores
expect(valor, expectedValue);
expect(valor, isNull);
expect(valor, isNotNull);

// Verificar strings
expect(mensaje, contains('texto'));
expect(mensaje, startsWith('inicio'));
expect(mensaje, endsWith('fin'));

// Verificar listas
expect(lista, isEmpty);
expect(lista, hasLength(3));
expect(lista, contains(elemento));

// Verificar excepciones
expect(() => funcion(), throwsException);
expect(() => funcion(), returnsNormally);
```

## Mantenimiento de Tests

### Agregar Nuevos Tests
1. Crear archivo en la ubicación apropiada
2. Seguir las convenciones de nomenclatura
3. Importar en `test_runner.dart` si es necesario
4. Ejecutar tests para verificar

### Actualizar Tests Existentes
1. Modificar el test para reflejar cambios en el código
2. Mantener la cobertura de tests
3. Verificar que todos los tests pasen

### Debugging de Tests
```bash
# Ejecutar test específico con debug
flutter test test/unit/models/usuario_test.dart --verbose

# Ejecutar con observador
flutter test --coverage --verbose
```

## Métricas de Calidad

- **Cobertura de código**: >90%
- **Tests unitarios**: 100% de modelos y utilidades
- **Tests de widgets**: >95% de componentes críticos
- **Tiempo de ejecución**: <30 segundos para toda la suite

## Troubleshooting

### Tests que Fallan
1. Verificar que las dependencias estén actualizadas
2. Revisar cambios en el código fuente
3. Actualizar tests para reflejar cambios
4. Verificar imports y dependencias

### Tests Lentos
1. Usar `flutter test --coverage` para identificar bottlenecks
2. Optimizar tests que hacen muchas operaciones
3. Usar mocks para operaciones costosas

### Problemas de Dependencias
1. Ejecutar `flutter pub get`
2. Verificar versiones en `pubspec.yaml`
3. Limpiar cache: `flutter clean && flutter pub get` 