import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/editar_muestra_operador.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ListadoMuestrasPage extends StatefulWidget {
  final Usuario? usuario;
  final DocumentSnapshot<Object?>? gestor;
  final DocumentSnapshot<Object?>? aparato;
  final String? color;
  final String? numeroSeguimiento;
  final DocumentSnapshot<Object?>? conteo;

  const ListadoMuestrasPage({
    super.key,
    this.usuario,
    this.gestor,
    this.aparato,
    this.color,
    this.numeroSeguimiento,
    this.conteo,
  });

  @override
  State<ListadoMuestrasPage> createState() => _ListadoMuestrasPageState();
}

class _ListadoMuestrasPageState extends State<ListadoMuestrasPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  List<DocumentSnapshot<Map<String, dynamic>>> muestras = [];

  @override
  void initState() {
    super.initState();
    _loadMuestras();
    // Sincronizar contadores de fracciones para todas las muestras del conteo
    print('🔧 DEBUG: Iniciando sincronización de contadores en initState');
    _sincronizarContadoresFracciones();
  }

  void _loadMuestras() {
    CollectionReference<Map<String, dynamic>> analisis = FirebaseFirestore
        .instance
        .collection("analisis");
    Query<Map<String, dynamic>> query = analisis
        .where("conteo", isEqualTo: widget.conteo?.id)
        .orderBy("fechaHora", descending: true);

    query.snapshots().listen((querySnapshot) {
      setState(() {
        muestras = querySnapshot.docs;
      });
    });
  }

  /// Sincroniza los contadores de fracciones para todas las muestras del conteo
  Future<void> _sincronizarContadoresFracciones() async {
    try {
      print(
        '🔧 DEBUG: Sincronizando contadores de fracciones para conteo: ${widget.conteo?.id}',
      );

      // Obtener todas las muestras del conteo
      QuerySnapshot muestrasSnapshot = await FirebaseFirestore.instance
          .collection("analisis")
          .where("conteo", isEqualTo: widget.conteo?.id)
          .get();

      print(
        '🔧 DEBUG: Total de muestras encontradas: ${muestrasSnapshot.docs.length}',
      );

      int muestrasCorregidas = 0;

      for (var muestraDoc in muestrasSnapshot.docs) {
        try {
          final muestraData = muestraDoc.data() as Map<String, dynamic>?;
          final muestraId = muestraData?['id'] ?? muestraDoc.id;

          print('🔧 DEBUG: Procesando muestra: $muestraId');

          // Obtener fracciones reales de la subcolección
          QuerySnapshot fraccionesSnapshot = await muestraDoc.reference
              .collection("fraccion")
              .get();

          int fraccionesReales = fraccionesSnapshot.docs.length;
          print('🔧 DEBUG: Fracciones reales encontradas: $fraccionesReales');

          // Obtener contador actual
          final fraccionData =
              muestraData?['fraccion'] as Map<String, dynamic>?;
          int contadorActual = fraccionData?['total'] ?? 0;
          print('🔧 DEBUG: Contador actual: $contadorActual');

          // Si hay inconsistencia, corregir
          if (contadorActual != fraccionesReales) {
            print(
              '⚠️ DEBUG: Inconsistencia detectada! Contador: $contadorActual, Reales: $fraccionesReales',
            );

            // Actualizar el contador en Firestore
            await muestraDoc.reference.update({
              'fraccion.total': fraccionesReales,
            });

            muestrasCorregidas++;
            print(
              '✅ DEBUG: Contador corregido para muestra $muestraId: $contadorActual → $fraccionesReales',
            );
          } else {
            print('✅ DEBUG: Contador correcto para muestra $muestraId');
          }
        } catch (e) {
          print('❌ ERROR corrigiendo muestra ${muestraDoc.id}: $e');
        }
      }

      if (muestrasCorregidas > 0) {
        print('✅ DEBUG: Total de muestras corregidas: $muestrasCorregidas');
        if (mounted) {
          ToastWidget.showSuccess(
            context,
            'Contadores de fracciones corregidos automáticamente',
            duration: const Duration(seconds: 2),
          );
        }
      } else {
        print('✅ DEBUG: Todos los contadores están sincronizados');
      }
    } catch (e) {
      print('❌ ERROR al sincronizar contadores: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          (widget.aparato?.data() as Map<String, dynamic>?)?['nombre'] ??
              'Muestras',
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("analisis")
            .where("conteo", isEqualTo: widget.conteo?.id)
            .orderBy("fechaHora", descending: true)
            .snapshots(),
        builder:
            (
              BuildContext context,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
            ) {
              if (snapshot.hasData && snapshot.data != null) {
                return RefreshIndicator(
                  onRefresh: () async {
                    print('🔄 DEBUG: Pull-to-refresh iniciado (Operador)');
                    // Forzar sincronización de contadores
                    await _sincronizarContadoresFracciones();
                    // Esperar un momento para que se actualice la UI
                    await Future.delayed(const Duration(milliseconds: 500));
                    print('✅ DEBUG: Pull-to-refresh completado (Operador)');
                  },
                  child: ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final muestra = snapshot.data!.docs[index];
                      return _buildMuestraCard(context, muestra);
                    },
                  ),
                );
              }
              return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
            },
      ),
    );
  }

  Widget _buildMuestraCard(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> muestra,
  ) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        title: Text(
          'Muestra #${muestra.data()?['id'] ?? ''}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Peso: ${muestra.data()?['peso']?.toString() ?? '0'} kg',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Color: ${muestra.data()?['color'] ?? ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: FirebaseFirestore.instance
                  .collection("aparato")
                  .doc(muestra.data()?['aparato'])
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return Text(
                    'Aparato: ${snapshot.data!.data()?['nombre'] ?? ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                }
                return const Text(
                  'Cargando...',
                  style: TextStyle(fontSize: 10),
                );
              },
            ),
          ],
        ),
        trailing: Icon(
          FontAwesomeIcons.penToSquare,
          color: Theme.of(context).primaryColor,
        ),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditarMuestraOperadorPage(
                usuario: widget.usuario,
                muestra: muestra,
                aparato:
                    widget.aparato as DocumentSnapshot<Map<String, dynamic>>?,
              ),
            ),
          );
          if (result != null) {
            ToastWidget.showSuccess(context, result);
          }
        },
      ),
    );
  }
}
