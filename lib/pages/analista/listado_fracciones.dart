import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/editar_fraccion.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class ListadoFraccionesPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> aparato;
  final DocumentSnapshot<Object?> muestra;
  final bool eliminable;

  const ListadoFraccionesPage({
    super.key,
    required this.usuario,
    required this.aparato,
    required this.muestra,
    required this.eliminable,
  });

  @override
  State<ListadoFraccionesPage> createState() => _ListadoFraccionesPageState();
}

class _ListadoFraccionesPageState extends State<ListadoFraccionesPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  bool loading = false;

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
      QuerySnapshot fraccionesSnapshot = await widget.muestra.reference
          .collection("fraccion")
          .get();

      int fraccionesReales = fraccionesSnapshot.docs.length;
      print('🔧 DEBUG: Fracciones reales encontradas: $fraccionesReales');

      // Obtener el contador actual
      DocumentSnapshot muestraSnapshot = await widget.muestra.reference.get();
      final muestraData = muestraSnapshot.data() as Map<String, dynamic>?;
      final fraccionData = muestraData?['fraccion'] as Map<String, dynamic>?;
      int contadorActual = fraccionData?['total'] ?? 0;

      print('🔧 DEBUG: Contador actual: $contadorActual');

      // Si hay inconsistencia, corregir el contador
      if (contadorActual != fraccionesReales) {
        print(
          '⚠️ DEBUG: Inconsistencia detectada! Contador: $contadorActual, Reales: $fraccionesReales',
        );

        await widget.muestra.reference.update({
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

  @override
  Widget build(BuildContext context) {
    final muestraData = widget.muestra.data() as Map<String, dynamic>?;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: Text(muestraData?['id']?.toString() ?? '')),
      body: StreamBuilder<QuerySnapshot<Object?>>(
        stream: widget.muestra.reference.collection("fraccion").snapshots(),
        builder: (_, fSnapshot) {
          // Debug: Mostrar información sobre la consulta
          print(
            '🔍 DEBUG: Consultando fracciones para muestra: ${widget.muestra.id}',
          );
          print(
            '🔍 DEBUG: Estado de la consulta: ${fSnapshot.connectionState}',
          );
          print('🔍 DEBUG: Tiene datos: ${fSnapshot.hasData}');
          print(
            '🔍 DEBUG: Número de fracciones: ${fSnapshot.data?.docs.length ?? 0}',
          );

          // Debug adicional: Verificar la consulta específica
          print(
            '🔍 DEBUG: Ruta de la consulta: ${widget.muestra.reference.path}/fraccion',
          );
          print('🔍 DEBUG: Documento de muestra ID: ${widget.muestra.id}');
          print(
            '🔍 DEBUG: Documento de muestra path: ${widget.muestra.reference.path}',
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

          // Debug adicional: Verificar datos de la muestra
          final muestraData = widget.muestra.data() as Map<String, dynamic>?;
          print('🔍 DEBUG: Datos de la muestra:');
          print('   - ID: ${muestraData?['id']}');
          print('   - Estado: ${muestraData?['estado']}');
          print('   - Versión: ${muestraData?['version']}');
          print('   - Fraccion: ${muestraData?['fraccion']}');
          print(
            '   - Tiene campo fraccion: ${muestraData?.containsKey('fraccion')}',
          );
          if (muestraData?.containsKey('fraccion') == true) {
            final fraccionData =
                muestraData!['fraccion'] as Map<String, dynamic>?;
            print('   - Fraccion.total: ${fraccionData?['total']}');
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
                print('🔄 DEBUG: Pull-to-refresh iniciado (Fracciones)');
                // Forzar sincronización de contadores
                await _sincronizarContadorFracciones();
                // Esperar un momento para que se actualice la UI
                await Future.delayed(const Duration(milliseconds: 500));
                print('✅ DEBUG: Pull-to-refresh completado (Fracciones)');
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: fSnapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FraccionWidget(
                      fraccion: fSnapshot.data!.docs[index],
                      aparato: widget.aparato,
                      eliminable: widget.eliminable,
                      muestra: widget.muestra,
                    ),
                  );
                },
              ),
            );
          }
          return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: loading
            ? null
            : () async {
                setState(() => loading = true);

                print('🔧 DEBUG: Iniciando creación de fracción...');
                print('🔧 DEBUG: ID de la muestra: ${widget.muestra.id}');

                try {
                  // Usar WriteBatch para transacción atómica
                  WriteBatch batch = FirebaseFirestore.instance.batch();

                  // 1. Incrementar contador
                  FieldValue iFraccion = FieldValue.increment(1);
                  batch.update(widget.muestra.reference, {
                    'fraccion.total': iFraccion,
                  });
                  print(
                    '✅ DEBUG: Contador de fracción preparado para actualización',
                  );

                  // 2. Obtener datos actualizados
                  DocumentSnapshot<Object?> analisis = await widget
                      .muestra
                      .reference
                      .get();
                  final analisisData = analisis.data() as Map<String, dynamic>?;
                  final fraccionData =
                      analisisData?['fraccion'] as Map<String, dynamic>?;

                  print('🔧 DEBUG: Datos de análisis: $analisisData');
                  print('🔧 DEBUG: Datos de fracción: $fraccionData');

                  String fraccionId =
                      '${analisisData?['id']}-${fraccionData?['total']}';
                  print('🔧 DEBUG: ID de fracción a crear: $fraccionId');

                  // 3. Crear documento de fracción
                  DocumentReference<Object?> fraccionRef = widget
                      .muestra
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
                        eliminable: widget.eliminable,
                      ),
                    ),
                  );

                  setState(() => loading = false);

                  if (message != null) {
                    ToastWidget.showSuccess(
                      context,
                      message,
                      duration: const Duration(seconds: 3),
                    );
                  }
                } catch (e) {
                  print('❌ ERROR al crear fracción: $e');
                  setState(() => loading = false);
                  ToastWidget.showError(
                    context,
                    'Error al crear fracción: $e',
                    duration: const Duration(seconds: 5),
                  );
                }
              },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _FraccionWidget extends StatelessWidget {
  final DocumentSnapshot<Object?> fraccion;
  final DocumentSnapshot<Object?> aparato;
  final DocumentSnapshot<Object?> muestra;
  final bool eliminable;

  const _FraccionWidget({
    required this.fraccion,
    required this.aparato,
    required this.muestra,
    required this.eliminable,
  });

  @override
  Widget build(BuildContext context) {
    final aparatoData = aparato.data() as Map<String, dynamic>?;
    final muestraData = muestra.data() as Map<String, dynamic>?;
    final fraccionData = fraccion.data() as Map<String, dynamic>?;

    final grupos = aparatoData?['grupos'] as Map<String, dynamic>?;
    final color = muestraData?['color']?.toString() ?? '';
    final grupo = grupos?[color]?.toString() ?? '';

    TextStyle capTS =
        Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black) ??
        const TextStyle(color: Colors.black);
    TextStyle valTS =
        Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.normal) ??
        const TextStyle(fontWeight: FontWeight.normal);

    return Card(
      elevation: 2.5,
      color: Colors.white,
      child: InkWell(
        onTap: () async {
          String? message = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditarFraccionPage(
                aparato: aparato,
                analisis: muestra,
                fraccion: fraccion,
                eliminable: eliminable,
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header con ID y indicador de color
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fraccionData?['id']?.toString() ?? '',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[800],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Indicador de color del grupo
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getColor(grupo),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: _getColor(grupo).withOpacity(0.3),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Información de la fracción en formato más compacto
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Plástico:", style: capTS.copyWith(fontSize: 11)),
                        Text(
                          "${fraccionData?['plastico'] ?? ''}",
                          style: valTS.copyWith(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Color:", style: capTS.copyWith(fontSize: 11)),
                        Text(
                          "${fraccionData?['color'] ?? ''}",
                          style: valTS.copyWith(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Peso (g):", style: capTS.copyWith(fontSize: 11)),
                        Text(
                          "${fraccionData?['peso'] ?? ''}",
                          style: valTS.copyWith(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("ppm (Br):", style: capTS.copyWith(fontSize: 11)),
                        Text(
                          "${fraccionData?['pprBr'] ?? ''}",
                          style: valTS.copyWith(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
}
