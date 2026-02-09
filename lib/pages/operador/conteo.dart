import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/consultar_conteo_aparatos.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

class ConteoPage extends StatelessWidget {
  final Usuario usuario;
  final String numeroManifiesto;
  final bool mostrarControles;

  const ConteoPage({
    super.key,
    required this.usuario,
    required this.numeroManifiesto,
    this.mostrarControles = false,
  });

  Future<void> _showConfirmDialog(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> conteo,
  ) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dContext) {
        return AlertDialog(
          title: Text(
            "Confirmar",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          content: Text(
            '¿Esta seguro de querer eliminar este conteo?',
            style: Theme.of(context).textTheme.headlineMedium,
            softWrap: true,
          ),
          actions: <Widget>[
            ElevatedButton(
              child: Text(
                "Confirmar",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () async {
                Navigator.of(dContext).pop();
                await conteo.reference.delete();
              },
            ),
            ElevatedButton(
              child: Text(
                "Volver",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () {
                Navigator.of(dContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildItem(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> conteo,
  ) {
    final conteoData = conteo.data();
    if (conteoData == null) return const SizedBox.shrink();

    Timestamp? fsT = conteoData['fechaHora'] as Timestamp?;
    String fechaHora = fsT != null
        ? DateFormat("yyyy/MM/dd HH:mm:ss").format(fsT.toDate())
        : "Sin fecha";

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection("aparato")
          .doc(conteoData['aparato']?.toString())
          .get(),
      builder:
          (
            BuildContext cbContext,
            AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>> cSnapshot,
          ) {
            if (cSnapshot.hasData && cSnapshot.data != null) {
              final aparatoData = cSnapshot.data!.data();
              return ListTile(
                title: Text(
                  "${aparatoData?['nombre'] ?? ''} - ${conteoData['color'] ?? ''}",
                ),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      future: FirebaseFirestore.instance
                          .collection("usuario")
                          .doc(conteoData['usuario']?.toString())
                          .get(),
                      builder:
                          (
                            BuildContext cbContext,
                            AsyncSnapshot<
                              DocumentSnapshot<Map<String, dynamic>>
                            >
                            cSnapshot,
                          ) {
                            if (cSnapshot.hasData && cSnapshot.data != null) {
                              if (cSnapshot.data!.exists) {
                                final usuarioData = cSnapshot.data!.data();
                                return Text(
                                  usuarioData?['email']?.toString() ?? '',
                                );
                              } else {
                                return Text(
                                  "Usuario eliminado",
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey),
                                );
                              }
                            }
                            return Text(
                              conteoData['usuario']?.toString() ?? '',
                            );
                          },
                    ),
                    Text(
                      "Fecha y hora: $fechaHora",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                trailing: Text(
                  "${conteoData['cantidad'] ?? ''}",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                onTap: () async {
                  await Navigator.push(
                    cbContext,
                    MaterialPageRoute(
                      builder: (cbContext) => ConsultarConteoAparatosPage(
                        usuario: usuario,
                        aparato: cSnapshot.data!,
                        conteo: conteo,
                      ),
                    ),
                  );
                },
                onLongPress: () {
                  _showConfirmDialog(cbContext, conteo);
                },
              );
            } else {
              return ListTile(
                title: const Text("... - ..."),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text("..."),
                    Text(
                      "Fecha y hora: $fechaHora",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                trailing: Text(
                  "${conteoData['cantidad'] ?? ''}",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              );
            }
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(numeroManifiesto),
        actions: <Widget>[
          if (mostrarControles)
            IconButton(
              icon: const Icon(FontAwesomeIcons.floppyDisk),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("conteo")
            .where("gestor", isEqualTo: usuario.gestor?.id)
            .where("numeroManifiesto", isEqualTo: numeroManifiesto)
            .orderBy("fechaHora", descending: true)
            .snapshots(),
        builder:
            (
              BuildContext cbContext,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> cSnapshot,
            ) {
              if (cSnapshot.hasData && cSnapshot.data != null) {
                return GridView.extent(
                  shrinkWrap: true,
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 5,
                  children: cSnapshot.data!.docs
                      .map(
                        (DocumentSnapshot<Map<String, dynamic>> conteo) =>
                            _buildItem(cbContext, conteo),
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
