import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/editar_fraccion_operador.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ListadoFraccionesPage extends StatefulWidget {
  final Usuario? usuario;
  final DocumentSnapshot<Object?>? aparato;
  final DocumentSnapshot<Object?>? muestra;

  const ListadoFraccionesPage({
    super.key,
    this.usuario,
    this.aparato,
    this.muestra,
  });

  @override
  State<ListadoFraccionesPage> createState() => _ListadoFraccionesPageState();
}

class _ListadoFraccionesPageState extends State<ListadoFraccionesPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Sincronizar contador con fracciones reales al cargar la página
    _sincronizarContadorFracciones();
  }

  /// Sincroniza el contador de fracciones con las fracciones reales en la subcolección
  Future<void> _sincronizarContadorFracciones() async {
    try {
      print('🔧 DEBUG: Sincronizando contador de fracciones...');

      // Obtener todas las fracciones de la subcolección
      QuerySnapshot fraccionesSnapshot = await widget.muestra!.reference
          .collection("fraccion")
          .get();

      int fraccionesReales = fraccionesSnapshot.docs.length;
      print('🔧 DEBUG: Fracciones reales encontradas: $fraccionesReales');

      // Obtener el contador actual
      DocumentSnapshot muestraSnapshot = await widget.muestra!.reference.get();
      final muestraData = muestraSnapshot.data() as Map<String, dynamic>?;
      final fraccionData = muestraData?['fraccion'] as Map<String, dynamic>?;
      int contadorActual = fraccionData?['total'] ?? 0;

      print('🔧 DEBUG: Contador actual: $contadorActual');

      // Si hay inconsistencia, corregir el contador
      if (contadorActual != fraccionesReales) {
        print(
          '⚠️ DEBUG: Inconsistencia detectada! Contador: $contadorActual, Reales: $fraccionesReales',
        );

        await widget.muestra!.reference.update({
          'fraccion.total': fraccionesReales,
        });

        print(
          '✅ DEBUG: Contador corregido de $contadorActual a $fraccionesReales',
        );

        // Mostrar mensaje al usuario
        if (mounted) {
          ToastWidget.showSuccess(
            context,
            'Contador de fracciones corregido automáticamente',
            duration: const Duration(seconds: 2),
          );
        }
      } else {
        print('✅ DEBUG: Contador sincronizado correctamente');
      }
    } catch (e) {
      print('❌ ERROR al sincronizar contador: $e');
    }
  }

  Color _getColor(String grupo) {
    switch (grupo) {
      case 'LIBRE':
        return Colors.green;
      case 'SOSPECHOSO':
        return Colors.blue;
      case 'CONTAMINADO':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildFraccionWidget(
    BuildContext context,
    DocumentSnapshot<Object?> fraccion,
  ) {
    final aparatoData = widget.aparato?.data() as Map<String, dynamic>?;
    final muestraData = widget.muestra?.data() as Map<String, dynamic>?;
    final fraccionData = fraccion.data() as Map<String, dynamic>?;
    if (fraccionData == null) return const SizedBox.shrink();

    String grupo = aparatoData?['grupos']?[muestraData?['color']] ?? '';
    TextStyle capTS =
        Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black) ??
        const TextStyle();
    TextStyle valTS =
        Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.normal) ??
        const TextStyle();

    return Card(
      elevation: 2.5,
      color: _getColor(grupo),
      child: ListTile(
        title: Text(
          fraccionData['id']?.toString() ?? '',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        isThreeLine: true,
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(flex: 4, child: Text("Plástico:", style: capTS)),
                Expanded(
                  flex: 4,
                  child: Text(
                    "${fraccionData['plastico'] ?? ''}",
                    textAlign: TextAlign.right,
                    style: valTS,
                  ),
                ),
                const Expanded(flex: 1, child: Text("")),
                Expanded(flex: 4, child: Text("Color:", style: capTS)),
                Expanded(
                  flex: 4,
                  child: Text(
                    "${fraccionData['color'] ?? ''}",
                    textAlign: TextAlign.right,
                    style: valTS,
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(flex: 4, child: Text("Peso (g):", style: capTS)),
                Expanded(
                  flex: 3,
                  child: Text(
                    "${fraccionData['peso'] ?? ''}",
                    textAlign: TextAlign.right,
                    style: valTS,
                  ),
                ),
                const Expanded(flex: 1, child: Text("")),
                Expanded(flex: 4, child: Text("ppm (Br):", style: capTS)),
                Expanded(
                  flex: 3,
                  child: Text(
                    "${fraccionData['pprBr'] ?? ''}",
                    textAlign: TextAlign.right,
                    style: valTS,
                  ),
                ),
                const Expanded(flex: 1, child: Text("")),
                Expanded(flex: 6, child: Text("Incertidumbre:", style: capTS)),
                Expanded(
                  flex: 2,
                  child: Text(
                    "${fraccionData['incertidumbre'] ?? ''}",
                    textAlign: TextAlign.right,
                    style: valTS,
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () async {
          String? message = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditarFraccionPage(
                aparato: widget.aparato,
                analisis: widget.muestra,
                fraccion: fraccion,
              ),
            ),
          );
          if (message != null) {
            ToastWidget.showSuccess(
              context,
              message,
              duration: const Duration(seconds: 3),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muestraData = widget.muestra?.data() as Map<String, dynamic>?;
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(muestraData?['id']?.toString() ?? 'Fracciones'),
      ),
      body: StreamBuilder<QuerySnapshot<Object?>>(
        stream: widget.muestra?.reference.collection("fraccion").snapshots(),
        builder: (BuildContext fContext, AsyncSnapshot<QuerySnapshot<Object?>> fSnapshot) {
          // Debug: Mostrar información sobre la consulta
          print(
            '🔍 DEBUG: Consultando fracciones para muestra: ${widget.muestra?.id}',
          );
          print(
            '🔍 DEBUG: Estado de la consulta: ${fSnapshot.connectionState}',
          );
          print('🔍 DEBUG: Tiene datos: ${fSnapshot.hasData}');
          print(
            '🔍 DEBUG: Número de fracciones: ${fSnapshot.data?.docs.length ?? 0}',
          );

          // Debug: Verificar si hay documentos en la subcolección
          if (fSnapshot.hasData && fSnapshot.data != null) {
            print('🔍 DEBUG: Documentos encontrados:');
            for (int i = 0; i < fSnapshot.data!.docs.length; i++) {
              final doc = fSnapshot.data!.docs[i];
              final data = doc.data() as Map<String, dynamic>?;
              print('   - Documento ${i + 1}: ID=${doc.id}, Data=$data');

              // Verificar si la fracción tiene datos completos
              if (data != null) {
                bool tieneDatosCompletos =
                    data.containsKey('plastico') &&
                    data.containsKey('color') &&
                    data.containsKey('peso') &&
                    data.containsKey('pprBr');

                if (!tieneDatosCompletos) {
                  print('⚠️ DEBUG: Fracción ${doc.id} tiene datos incompletos');
                  print('   - plastico: ${data['plastico']}');
                  print('   - color: ${data['color']}');
                  print('   - peso: ${data['peso']}');
                  print('   - pprBr: ${data['pprBr']}');
                } else {
                  print('✅ DEBUG: Fracción ${doc.id} tiene datos completos');
                }
              }
            }
          }

          if (fSnapshot.hasError) {
            print('❌ ERROR en consulta de fracciones: ${fSnapshot.error}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar fracciones',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${fSnapshot.error}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (fSnapshot.hasData && fSnapshot.data != null) {
            if (fSnapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay fracciones registradas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Esta muestra no tiene fracciones registradas.\nPresiona el botón + para agregar una nueva fracción.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                print(
                  '🔄 DEBUG: Pull-to-refresh iniciado (Fracciones Operador)',
                );
                // Forzar sincronización de contadores
                await _sincronizarContadorFracciones();
                // Esperar un momento para que se actualice la UI
                await Future.delayed(const Duration(milliseconds: 500));
                print(
                  '✅ DEBUG: Pull-to-refresh completado (Fracciones Operador)',
                );
              },
              child: GridView.extent(
                shrinkWrap: true,
                maxCrossAxisExtent: 600,
                childAspectRatio: 4.2,
                children: fSnapshot.data!.docs
                    .map(
                      (DocumentSnapshot<Object?> dsFraccion) =>
                          _buildFraccionWidget(fContext, dsFraccion),
                    )
                    .toList(),
              ),
            );
          }
          return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(FontAwesomeIcons.plus, color: Colors.white),
        onPressed: () async {
          if (widget.muestra != null) {
            print('🔧 DEBUG: Iniciando creación de fracción (operador)...');
            print('🔧 DEBUG: ID de la muestra: ${widget.muestra!.id}');

            try {
              // Usar WriteBatch para transacción atómica
              WriteBatch batch = FirebaseFirestore.instance.batch();

              // 1. Incrementar contador
              FieldValue iFraccion = FieldValue.increment(1);
              batch.update(widget.muestra!.reference, {
                'fraccion.total': iFraccion,
              });
              print(
                '✅ DEBUG: Contador de fracción preparado para actualización',
              );

              // 2. Obtener datos actualizados
              DocumentSnapshot<Object?> analisis = await widget
                  .muestra!
                  .reference
                  .get();
              final analisisData = analisis.data() as Map<String, dynamic>?;

              print('🔧 DEBUG: Datos de análisis: $analisisData');

              if (analisisData != null) {
                String fraccionId =
                    '${analisisData['id']}-${analisisData['fraccion']?['total'] ?? 1}';
                print('🔧 DEBUG: ID de fracción a crear: $fraccionId');

                // 3. Crear documento de fracción
                DocumentReference<Object?> fraccionRef = widget
                    .muestra!
                    .reference
                    .collection("fraccion")
                    .doc();

                batch.set(fraccionRef, {'id': fraccionId});
                print(
                  '✅ DEBUG: Fracción preparada para creación con ID: ${fraccionRef.id}',
                );

                // 4. Ejecutar transacción atómica
                await batch.commit();
                print('✅ DEBUG: Transacción completada exitosamente');

                DocumentSnapshot<Object?> fraccion = await fraccionRef.get();
                print('✅ DEBUG: Fracción obtenida: ${fraccion.data()}');

                String? message = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditarFraccionPage(
                      aparato: widget.aparato,
                      analisis: widget.muestra,
                      fraccion: fraccion,
                    ),
                  ),
                );
                if (message != null) {
                  ToastWidget.showSuccess(
                    context,
                    message,
                    duration: const Duration(seconds: 3),
                  );
                }
              }
            } catch (e) {
              print('❌ ERROR al crear fracción (operador): $e');
              ToastWidget.showError(
                context,
                'Error al crear fracción: $e',
                duration: const Duration(seconds: 5),
              );
            }
          }
        },
      ),
    );
  }
}
