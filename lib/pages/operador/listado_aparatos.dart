import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/listado_colores.dart';
import 'package:araee/pages/operador/menu_operador.dart';
import 'package:araee/pages/operador/nueva_categoria.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class ListadoAparatosPage extends StatefulWidget {
  const ListadoAparatosPage({super.key});

  @override
  State<ListadoAparatosPage> createState() => _ListadoAparatosPageState();
}

class _ListadoAparatosPageState extends State<ListadoAparatosPage> {
  Usuario? usuario;

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  Future<void> _getUser() async {
    SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    usuario = await securityBloc.getUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aparatos"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NuevaCategoriaPage(usuario: usuario),
                ),
              );
            },
          ),
        ],
      ),
      drawer: usuario != null ? MenuOperadorPage(usuario: usuario!) : null,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("aparato")
            .orderBy("nombre")
            .snapshots(),
        builder:
            (
              BuildContext context,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
            ) {
              if (snapshot.hasData && snapshot.data != null) {
                return GridView.extent(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 4.8,
                  scrollDirection: Axis.vertical,
                  children: snapshot.data!.docs
                      .map(
                        (DocumentSnapshot<Map<String, dynamic>> aparato) =>
                            _buildAparato(context, aparato),
                      )
                      .toList(),
                );
              }
              return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
            },
      ),
    );
  }

  Widget _buildAparato(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> aparato,
  ) {
    final aparatoData = aparato.data();
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ListadoColoresPage(aparato: aparato, usuario: usuario),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: AutoSizeText(
                      aparatoData?['nombre']?.toString() ?? '',
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListadoColoresPage(
                            aparato: aparato,
                            usuario: usuario,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Categoría: ${aparatoData?['categoria']?.toString() ?? ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
