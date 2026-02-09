import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/revisar_solicitud.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:araee/widget/LoadingWidget.dart';

class ListadoSolicitudesPage extends StatelessWidget {
  final Usuario usuario;

  const ListadoSolicitudesPage({super.key, required this.usuario});

  Widget _buildSolicitud(
    BuildContext context,
    DocumentSnapshot<Object?> solicitud,
  ) {
    final solicitudData = solicitud.data() as Map<String, dynamic>?;
    TextStyle? capTS = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold);
    TextStyle? valTS = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.normal,
      fontSize: 10,
    );
    Timestamp? fsT = solicitudData?['fechaHora'];
    String fechaHora = fsT != null
        ? DateFormat("yyyy/MM/dd HH:mm").format(fsT.toDate())
        : '';
    Timestamp? fssT = solicitudData?['fechaHoraSolucion'];
    String fechaHoraSolucion = DateFormat(
      "yyyy/MM/dd HH:mm",
    ).format(fssT != null ? fssT.toDate() : (fsT?.toDate() ?? DateTime.now()));
    return ListTile(
      isThreeLine: true,
      title: Text(
        solicitudData?['nombre'] ?? '',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
      ),
      subtitle: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(flex: 2, child: Text("Solicita", style: capTS)),
              Expanded(
                flex: 8,
                child: FutureBuilder<DocumentSnapshot<Object?>>(
                  future: FirebaseFirestore.instance
                      .collection("usuario")
                      .doc(solicitudData?['solicita'])
                      .get(),
                  builder:
                      (
                        BuildContext abContext,
                        AsyncSnapshot<DocumentSnapshot<Object?>> aSnapshot,
                      ) {
                        final userData =
                            aSnapshot.data?.data() as Map<String, dynamic>?;
                        if (aSnapshot.hasData && userData != null) {
                          return Text(
                            "${userData["email"] ?? ''} $fechaHora",
                            textAlign: TextAlign.right,
                            style: valTS,
                            softWrap: false,
                          );
                        }
                        return Text(
                          "... $fechaHora",
                          textAlign: TextAlign.right,
                          style: valTS,
                        );
                      },
                ),
              ),
            ],
          ),
          solicitudData?['aprueba'] != null
              ? Row(
                  children: <Widget>[
                    Expanded(flex: 2, child: Text("Resuelve", style: capTS)),
                    Expanded(
                      flex: 8,
                      child: FutureBuilder<DocumentSnapshot<Object?>>(
                        future: FirebaseFirestore.instance
                            .collection("usuario")
                            .doc(solicitudData?['aprueba'])
                            .get(),
                        builder:
                            (
                              BuildContext abContext,
                              AsyncSnapshot<DocumentSnapshot<Object?>>
                              aSnapshot,
                            ) {
                              final userData =
                                  aSnapshot.data?.data()
                                      as Map<String, dynamic>?;
                              if (aSnapshot.hasData && userData != null) {
                                return Text(
                                  "${userData["email"] ?? ''} $fechaHoraSolucion",
                                  textAlign: TextAlign.right,
                                  style: valTS,
                                  softWrap: false,
                                );
                              }
                              return Text(
                                "... $fechaHoraSolucion",
                                textAlign: TextAlign.right,
                                style: valTS,
                              );
                            },
                      ),
                    ),
                  ],
                )
              : const SizedBox(height: 0),
          solicitudData?['equivalente'] != null
              ? Row(
                  children: <Widget>[
                    Expanded(
                      flex: 4,
                      child: Text("RAEE recomendado", style: capTS),
                    ),
                    Expanded(
                      flex: 6,
                      child: Text(
                        solicitudData?['equivalente'] ?? '',
                        textAlign: TextAlign.right,
                        style: valTS,
                      ),
                    ),
                  ],
                )
              : const SizedBox(height: 0),
          const Divider(),
        ],
      ),
      trailing: _getIcon(solicitudData?['estado'] ?? ''),
      onTap: () {
        if (solicitudData?['estado'] != "aprobada" &&
            solicitudData?['estado'] != "rechazada") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  RevisarSolicitudPage(usuario: usuario, solicitud: solicitud),
            ),
          );
        }
      },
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
          FontAwesomeIcons.circleQuestion,
          color: Colors.blue,
          size: 48,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Solicitud nuevo RAEE")),
      body: StreamBuilder<QuerySnapshot<Object?>>(
        stream: FirebaseFirestore.instance
            .collection("solicitudes")
            .orderBy("fechaHora", descending: true)
            .snapshots(),
        builder:
            (
              BuildContext abContext,
              AsyncSnapshot<QuerySnapshot<Object?>> aSnapshot,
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
                        (DocumentSnapshot<Object?> analisis) =>
                            _buildSolicitud(abContext, analisis),
                      )
                      .toList(),
                );
              }
              return LoadingWidget.withSpinKit(
                color: Theme.of(context).primaryColor,
              );
            },
      ),
    );
  }
}
