import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:araee/model/Usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:araee/widget/ToastWidget.dart';

import 'editar_muestra_operador.dart';

/// Esta es la pagina a la que se accede desde el principio
class ListadoMuestrasOperadorPage extends StatefulWidget {
  final Usuario? usuario;
  final DateTime? fechaSeleccionada;
  final int? selectedIndex;

  const ListadoMuestrasOperadorPage({
    super.key,
    this.usuario,
    this.fechaSeleccionada,
    this.selectedIndex,
  });

  @override
  State<ListadoMuestrasOperadorPage> createState() =>
      _ListadoMuestrasOperadorPageState();
}

class _ListadoMuestrasOperadorPageState
    extends State<ListadoMuestrasOperadorPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _bottomSelectedIndex = 0;

  @override
  void initState() {
    _bottomSelectedIndex = widget.selectedIndex ?? _bottomSelectedIndex;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Color _getColor(String? grupo) {
    switch (grupo) {
      case 'LIBRE':
        return Colors.green;
      case 'SOSPECHOSO':
        return Colors.blue;
      case 'CONTAMINADO':
        return Colors.red;
      default:
        return Colors.white;
    }
  }

  Widget _buildMuestra(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> muestra,
  ) {
    final data = muestra.data();
    if (data == null) return const SizedBox.shrink();

    Timestamp? fsT = data['fechaHora'] as Timestamp?;
    String fechaHora = fsT != null
        ? DateFormat("yyyy/MM/dd HH:mm:ss").format(fsT.toDate())
        : 'Sin fecha';

    return Card(
      elevation: 2,
      child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection("aparato")
            .doc(data['aparato'])
            .get(),
        builder:
            (
              BuildContext aContext,
              AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>> aSnapshot,
            ) {
              final aparatoData = aSnapshot.data?.data();
              final grupos = aparatoData?['grupos'] as Map<String, dynamic>?;
              final colorGrupo = grupos?[data['color']] as String?;

              return ListTile(
                title: Text(
                  '${data['id'] ?? '...'}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontSize: 24),
                ),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      aparatoData != null ? "${aparatoData['nombre']}" : "...",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      "Fecha y hora: $fechaHora",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                trailing: Icon(
                  data["estado"] == 0
                      ? FontAwesomeIcons.clipboard
                      : FontAwesomeIcons.solidClipboard,
                  color: _getColor(colorGrupo),
                ),
                onTap: () async {
                  String? message = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditarMuestraOperadorPage(
                        usuario: widget.usuario,
                        muestra: muestra,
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
              );
            },
      ),
    );
  }

  Color _getDecorationColor(int estado) {
    switch (estado) {
      case 0:
        return Colors.redAccent;
      case 1:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<Widget> groupByDate(
    List<DocumentSnapshot<Map<String, dynamic>>> muestras,
  ) {
    Map<String, num> mapCount = <String, num>{};
    for (DocumentSnapshot<Map<String, dynamic>> muestra in muestras) {
      final data = muestra.data();
      if (data != null) {
        Timestamp? fechaHora = data["fechaHora"] as Timestamp?;
        if (fechaHora != null) {
          String key = DateFormat("yyyy/MM/dd").format(fechaHora.toDate());
          num qt = mapCount[key] ?? 0;
          mapCount[key] = qt + 1;
        }
      }
    }

    List<Widget> retValue = <Widget>[];
    mapCount.forEach((String key, num qt) {
      retValue.add(
        Card(
          elevation: 2,
          child: ListTile(
            title: Text(key, style: Theme.of(context).textTheme.titleMedium),
            trailing: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getDecorationColor(_bottomSelectedIndex),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  "$qt",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListadoMuestrasOperadorPage(
                    usuario: widget.usuario,
                    fechaSeleccionada: DateFormat(
                      "yyyy/MM/dd HH:mm:ss",
                    ).parse("$key 00:00:00"),
                    selectedIndex: _bottomSelectedIndex,
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
    return retValue;
  }

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection("analisis")
        .where("gestor", isEqualTo: widget.usuario?.gestor?.id)
        .where("estado", isEqualTo: _bottomSelectedIndex);

    if (widget.fechaSeleccionada == null) {
      query = query.orderBy("fechaHora", descending: true);
    }

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text("Muestras")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder:
            (
              BuildContext context,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
            ) {
              if (snapshot.hasData && snapshot.data != null) {
                List<DocumentSnapshot<Map<String, dynamic>>> muestras =
                    snapshot.data!.docs;

                if (widget.fechaSeleccionada != null) {
                  return ListView.builder(
                    itemCount: muestras.length,
                    itemBuilder: (context, index) {
                      return _buildMuestra(context, muestras[index]);
                    },
                  );
                } else {
                  return ListView(children: groupByDate(muestras));
                }
              }
              return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
            },
      ),
    );
  }
}
