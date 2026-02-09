import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:araee/widget/ToastWidget.dart';

void main() {
  group('ToastWidget - Tests de Widgets', () {
    testWidgets('ToastWidget.showSuccess muestra toast de éxito', (
      WidgetTester tester,
    ) async {
      // Construir la aplicación
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    ToastWidget.showSuccess(context, 'Operación exitosa'),
                child: const Text('Mostrar Toast'),
              ),
            ),
          ),
        ),
      );

      // Encontrar y presionar el botón
      await tester.tap(find.text('Mostrar Toast'));
      await tester.pump();

      // Verificar que el toast se muestra
      expect(find.text('Operación exitosa'), findsOneWidget);
    });

    testWidgets('ToastWidget.showError muestra toast de error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    ToastWidget.showError(context, 'Error en la operación'),
                child: const Text('Mostrar Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Error'));
      await tester.pump();

      expect(find.text('Error en la operación'), findsOneWidget);
    });

    testWidgets('ToastWidget.showWarning muestra toast de advertencia', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    ToastWidget.showWarning(context, 'Advertencia importante'),
                child: const Text('Mostrar Warning'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Warning'));
      await tester.pump();

      expect(find.text('Advertencia importante'), findsOneWidget);
    });

    testWidgets('ToastWidget.showInfo muestra toast de información', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    ToastWidget.showInfo(context, 'Información importante'),
                child: const Text('Mostrar Info'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Info'));
      await tester.pump();

      expect(find.text('Información importante'), findsOneWidget);
    });

    testWidgets(
      'ToastWidget.showErrorWithSuggestion muestra error con sugerencia',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => ToastWidget.showErrorWithSuggestion(
                    context,
                    'Error de conexión',
                    'Verifique su internet',
                  ),
                  child: const Text('Mostrar Error con Sugerencia'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mostrar Error con Sugerencia'));
        await tester.pump();

        expect(find.text('Error de conexión'), findsOneWidget);
        expect(find.text('Verifique su internet'), findsOneWidget);
      },
    );

    testWidgets('ToastWidget con duración personalizada', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ToastWidget.showSuccess(
                  context,
                  'Toast corto',
                  duration: const Duration(seconds: 1),
                ),
                child: const Text('Mostrar Toast Corto'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Toast Corto'));
      await tester.pump();

      expect(find.text('Toast corto'), findsOneWidget);
    });

    testWidgets('ToastWidget con isRecoverable = false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ToastWidget.showErrorWithSuggestion(
                  context,
                  'Error crítico',
                  'Contacte soporte',
                  isRecoverable: false,
                ),
                child: const Text('Mostrar Error Crítico'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Error Crítico'));
      await tester.pump();

      expect(find.text('Error crítico'), findsOneWidget);
      expect(find.text('Contacte soporte'), findsOneWidget);
    });

    testWidgets('ToastWidget desaparece automáticamente', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ToastWidget.showSuccess(
                  context,
                  'Toast temporal',
                  duration: const Duration(milliseconds: 100),
                ),
                child: const Text('Mostrar Toast Temporal'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar Toast Temporal'));
      await tester.pump();

      // Verificar que el toast aparece
      expect(find.text('Toast temporal'), findsOneWidget);

      // Esperar a que desaparezca
      await tester.pump(const Duration(milliseconds: 300));

      // Verificar que el toast desapareció
      expect(find.text('Toast temporal'), findsNothing);
    });

    testWidgets('Múltiples toasts se muestran correctamente', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        ToastWidget.showSuccess(context, 'Éxito 1'),
                    child: const Text('Toast 1'),
                  ),
                  ElevatedButton(
                    onPressed: () => ToastWidget.showError(context, 'Error 1'),
                    child: const Text('Toast 2'),
                  ),
                  ElevatedButton(
                    onPressed: () => ToastWidget.showInfo(context, 'Info 1'),
                    child: const Text('Toast 3'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Mostrar múltiples toasts
      await tester.tap(find.text('Toast 1'));
      await tester.tap(find.text('Toast 2'));
      await tester.tap(find.text('Toast 3'));
      await tester.pump();

      // Verificar que todos los toasts se muestran
      expect(find.text('Éxito 1'), findsOneWidget);
      expect(find.text('Error 1'), findsOneWidget);
      expect(find.text('Info 1'), findsOneWidget);
    });
  });
}
