import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/editar_muestra_analista.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:araee/widget/ToastWidget.dart';

class ListadoColoresPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> gestor;
  final DocumentSnapshot<Object?> aparato;

  const ListadoColoresPage({
    super.key,
    required this.usuario,
    required this.gestor,
    required this.aparato,
  });

  @override
  State<ListadoColoresPage> createState() => _ListadoColoresPageState();
}

class _ListadoColoresPageState extends State<ListadoColoresPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  final HttpsCallable getSampleId = FirebaseFunctions.instance.httpsCallable(
    'getSampleId',
  );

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

  Widget _buildAparato(
    BuildContext context,
    DocumentSnapshot<Object?> gestor,
    String color,
  ) {
    final aparatoData = widget.aparato.data() as Map<String, dynamic>?;
    final grupos = aparatoData?['grupos'] as Map<String, dynamic>?;

    return Card(
      elevation: 2.5,
      color: _getColor(grupos?[color] ?? ''),
      child: ListTile(
        title: Text(color, style: Theme.of(context).textTheme.headlineLarge),
        onTap: () async {
          DocumentReference<Object?> aRef = FirebaseFirestore.instance
              .collection("analisis")
              .doc();
          try {
            HttpsCallableResult result = await getSampleId.call(
              <String, dynamic>{
                'aparato': widget.aparato.id,
                'color': color,
                'count': 1,
              },
            );
            num count = result.data;
            WriteBatch batch = FirebaseFirestore.instance.batch();
            batch.set(aRef, {
              'id':
                  "${aparatoData?["codigo"]?.toString() ?? ''}-${color.substring(0, 3)}-$count",
              'gestor': widget.gestor.id,
              'usuario': widget.usuario.id,
              'aparato': widget.aparato.id,
              'color': color,
              'version': 3,
              'estado': 0,
              'fechaHora': DateTime.now(),
              'fraccion': {'total': 0},
            });
            /*
              FieldValue iMuestra = FieldValue.increment(1);
              batch.update(
                widget.gestor.reference,
                {
                  'muestras.${widget.aparato.id}-$color': iMuestra,
                  'muestras.${widget.aparato.id}': iMuestra,
                  'muestras.total': iMuestra
                },
              );
              */
            await batch.commit();
          } catch (error) {
            print("Error inesperado: $error");
            ToastWidget.showError(
              context,
              "Ocurrió un error inesperado, intente nuevamente.\nSi el problema persiste contacte al administrador copiando el siguiente código de error: $error",
              duration: const Duration(seconds: 3),
            );
          }
          DocumentSnapshot<Object?> muestra = await aRef.get();
          if (muestra.exists) {
            String? message = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditarMuestraAnalistaPage(
                  usuario: widget.usuario,
                  aparato: widget.aparato,
                  muestra: muestra,
                ),
              ),
            );
            Navigator.of(context).pop(message);
          } else {
            print("falta agrega algun mensaje raro de alerta amiguito");
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aparatoData = widget.aparato.data() as Map<String, dynamic>?;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: Text(aparatoData?['nombre']?.toString() ?? '')),
      body: GridView.extent(
        shrinkWrap: true,
        maxCrossAxisExtent: 600,
        childAspectRatio: 5,
        children: ["BLANCO", "NEGRO", "OTROS"]
            .map((String color) => _buildAparato(context, widget.gestor, color))
            .toList(),
      ),
    );
  }
}
