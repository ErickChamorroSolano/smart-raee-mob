import 'package:araee/model/Usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

class ListadoSolicitudesPage extends StatelessWidget {
  final Usuario usuario;

  const ListadoSolicitudesPage({super.key, required this.usuario});

  Widget _buildSolicitud(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> solicitud,
  ) {
    TextStyle capTS = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold);
    TextStyle valTS = Theme.of(context).textTheme.bodySmall!.copyWith(
      fontWeight: FontWeight.normal,
      fontSize: 10,
    );
    Timestamp fsT = solicitud.data()!['fechaHora'];
    String fechaHora = DateFormat(
      "yyyy/MM/dd HH:mm",
    ).format(fsT.toDate() ?? DateTime.now());

    return Card(
      child: InkWell(
        onTap: () {
          // Navegar a la página de revisión de solicitud
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Solicitud: ${solicitud.data()?['estado'] ?? ''}',
                          style: capTS,
                        ),
                        Text('Fecha: $fechaHora', style: valTS),
                      ],
                    ),
                  ),
                  _getIcon(solicitud.data()?['estado'] ?? ''),
                ],
              ),
              const SizedBox(height: 8),
              FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection("usuario")
                    .doc(solicitud.data()?["solicita"])
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    return Text(
                      'Solicita: ${snapshot.data!.data()?['email'] ?? ''}',
                      style: valTS,
                    );
                  }
                  return const Text(
                    'Cargando...',
                    style: TextStyle(fontSize: 10),
                  );
                },
              ),
              if (solicitud.data()?["aprueba"] != null)
                FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  future: FirebaseFirestore.instance
                      .collection("usuario")
                      .doc(solicitud.data()?["aprueba"])
                      .get(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      return Text(
                        'Aprueba: ${snapshot.data!.data()?['email'] ?? ''}',
                        style: valTS,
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
        ),
      ),
    );
  }

  Icon _getIcon(String estado) {
    switch (estado) {
      case 'aprobada':
        return const Icon(
          FontAwesomeIcons.check,
          color: Colors.green,
          size: 48,
        );
      case 'rechazada':
        return const Icon(FontAwesomeIcons.xmark, color: Colors.red, size: 48);
      default:
        return const Icon(
          FontAwesomeIcons.question,
          color: Colors.blue,
          size: 48,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Solicitudes RAEE")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("solicitudes")
            .where("gestor", isEqualTo: usuario.gestor!.id)
            .orderBy("fechaHora", descending: true)
            .snapshots(),
        builder:
            (
              BuildContext abContext,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> aSnapshot,
            ) {
              if (aSnapshot.hasData && aSnapshot.data != null) {
                return GridView.extent(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 4.8,
                  scrollDirection: Axis.vertical,
                  children: aSnapshot.data!.docs
                      .map(
                        (DocumentSnapshot<Map<String, dynamic>> analisis) =>
                            _buildSolicitud(abContext, analisis),
                      )
                      .toList(),
                );
              }
              return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
            },
      ),
    );
  }
}
