import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/listado_colores.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ListadoAparatosPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> gestor;

  const ListadoAparatosPage({
    super.key,
    required this.usuario,
    required this.gestor,
  });

  @override
  State<ListadoAparatosPage> createState() => _ListadoAparatosPageState();
}

class _ListadoAparatosPageState extends State<ListadoAparatosPage> {
  Widget _buildAparato(
    BuildContext context,
    DocumentSnapshot<Object?> aparato,
  ) {
    final aparatoData = aparato.data() as Map<String, dynamic>?;
    return Card(
      elevation: 2.5,
      child: ListTile(
        title: Text(
          aparatoData?['nombre']?.toString() ?? '',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        trailing: Icon(
          FontAwesomeIcons.plus,
          color: Theme.of(context).primaryColor,
        ),
        onTap: () async {
          String? message = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListadoColoresPage(
                usuario: widget.usuario,
                gestor: widget.gestor,
                aparato: aparato,
              ),
            ),
          );
          Navigator.of(context).pop(message);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Muestras")),
      body: StreamBuilder<QuerySnapshot<Object?>>(
        stream: FirebaseFirestore.instance
            .collection("aparato")
            .orderBy("nombre")
            .snapshots(),
        builder:
            (
              BuildContext abContext,
              AsyncSnapshot<QuerySnapshot<Object?>> aSnapshot,
            ) {
              if (aSnapshot.hasData && aSnapshot.data != null) {
                return GridView.extent(
                  shrinkWrap: true,
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 5,
                  children: aSnapshot.data!.docs
                      .map(
                        (DocumentSnapshot<Object?> aparato) =>
                            _buildAparato(abContext, aparato),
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
