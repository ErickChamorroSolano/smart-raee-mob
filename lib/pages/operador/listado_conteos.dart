import 'package:araee/model/Usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'conteo.dart';

class ListadoConteosPage extends StatelessWidget {
  final Usuario usuario;

  const ListadoConteosPage({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Conteos")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("conteo")
            .where("gestor", isEqualTo: usuario.gestor?.id)
            .orderBy("fechaHora", descending: true)
            .snapshots(),
        builder:
            (
              BuildContext cbContext,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> cSnapshot,
            ) {
              if (cSnapshot.hasData && cSnapshot.data != null) {
                Map<String, num> conteos = {};
                for (var conteo in cSnapshot.data!.docs) {
                  final data = conteo.data();
                  final numeroManifiesto = data['numeroManifiesto'] as String?;
                  final cantidad = data['cantidad'] as num? ?? 0;
                  if (numeroManifiesto != null) {
                    conteos[numeroManifiesto] =
                        (conteos[numeroManifiesto] ?? 0) + cantidad;
                  }
                }

                return GridView.extent(
                  shrinkWrap: true,
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 5,
                  children: conteos.entries
                      .map(
                        (MapEntry<String, num> item) => Card(
                          child: ListTile(
                            title: Text(item.key),
                            trailing: Text(
                              "${item.value}",
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ConteoPage(
                                    usuario: usuario,
                                    numeroManifiesto: item.key,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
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
