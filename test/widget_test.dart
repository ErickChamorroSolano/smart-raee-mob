// Tests de widgets para Smart RAEE
//
// Este archivo contiene tests de widgets básicos para la aplicación.
// Para tests más específicos, ver los archivos en test/unit/ y test/integration/

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:araee/main.dart';

void main() {
  group('Smart RAEE - Tests de Widgets', () {
    testWidgets('La aplicación se inicia correctamente', (
      WidgetTester tester,
    ) async {
      // Construir la aplicación sin Firebase para tests
      await tester.pumpWidget(MyApp());

      // Verificar que la aplicación se construye sin errores
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('La aplicación muestra el título correcto', (
      WidgetTester tester,
    ) async {
      // Construir la aplicación
      await tester.pumpWidget(MyApp());

      // Verificar que el título de la aplicación es correcto
      expect(find.text('Smart RAEE'), findsOneWidget);
    });

    testWidgets('La aplicación tiene el tema correcto', (
      WidgetTester tester,
    ) async {
      // Construir la aplicación
      await tester.pumpWidget(MyApp());

      // Verificar que el tema primario es el correcto
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme?.primaryColor, const Color(0xFF067a82));
    });
  });
}
