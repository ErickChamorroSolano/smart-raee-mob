import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/editar_muestra_analista.dart';
import 'package:araee/pages/analista/listado_aparatos.dart';

import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/widget/WaitingWidget.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:araee/widget/LoadingWidget.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ListadoMuestrasPage extends StatefulWidget {
  final DateTime? fechaSeleccionada;
  final int? selectedIndex;

  const ListadoMuestrasPage({
    super.key,
    this.fechaSeleccionada,
    this.selectedIndex,
  });

  @override
  State<ListadoMuestrasPage> createState() => _ListadoMuestrasPageState();
}

class _ListadoMuestrasPageState extends State<ListadoMuestrasPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  SharedPreferences? _sharedPreferences;
  int _bottomSelectedIndex = -1;

  @override
  void initState() {
    if (widget.selectedIndex != null) {
      _bottomSelectedIndex = widget.selectedIndex!;
    } else {
      SharedPreferences.getInstance().then((
        SharedPreferences sharedPreferences,
      ) {
        _sharedPreferences = sharedPreferences;
        if (_sharedPreferences!.containsKey("lmBottomSelectedIndex")) {
          setState(() {
            _bottomSelectedIndex =
                _sharedPreferences!.getInt("lmBottomSelectedIndex") ?? 0;
            print("lmBottomSelectedIndex :: get :: $_bottomSelectedIndex");
          });
        } else {
          _bottomSelectedIndex = 0;
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    if (_sharedPreferences != null) {
      _sharedPreferences!
          .setInt("lmBottomSelectedIndex", _bottomSelectedIndex)
          .then((bool result) {
            print("lmBottomSelectedIndex :: set :: $_bottomSelectedIndex");
          });
    }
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

  bool _isFracciones(num? version, String? grupo) {
    switch (grupo) {
      case 'LIBRE':
        return version != null && version == 3;
      case 'SOSPECHOSO':
        return true;
      case 'CONTAMINADO':
        return false;
      default:
        return false;
    }
  }

  Widget _buildMuestra(
    BuildContext context,
    Usuario usuario,
    DocumentSnapshot<Object?> muestra,
  ) {
    final muestraData = muestra.data() as Map<String, dynamic>?;
    Timestamp? fsT = muestraData?['fechaHora'];
    String fechaHora = fsT != null
        ? DateFormat("yyyy/MM/dd HH:mm:ss").format(fsT.toDate())
        : '';
    return Card(
      elevation: 2,
      child: FutureBuilder<DocumentSnapshot<Object?>>(
        future: FirebaseFirestore.instance
            .collection("aparato")
            .doc(muestraData?['aparato']?.toString())
            .get(),
        builder:
            (
              BuildContext aContext,
              AsyncSnapshot<DocumentSnapshot<Object?>> aSnapshot,
            ) {
              final aparatoData =
                  aSnapshot.data?.data() as Map<String, dynamic>?;
              final grupo = aparatoData?['grupos']?[muestraData?['color']]
                  ?.toString();
              return ListTile(
                title: Text(
                  '${muestraData?['id'] ?? '...'}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 24),
                ),
                subtitle: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      aSnapshot.hasData && aparatoData != null
                          ? "${aparatoData['nombre']}"
                          : "...",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      "Fecha y hora: $fechaHora",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                trailing: Container(
                  width: 60,
                  height: 40,
                  color: _getColor(grupo),
                  padding: const EdgeInsets.only(
                    top: 8,
                    left: 4,
                    right: 4,
                    bottom: 4,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      AutoSizeText(
                        (_isFracciones(muestraData?['version'] as num?, grupo)
                            ? ((muestraData?['fraccion']
                                          as Map<String, dynamic>?)?['total']
                                      ?.toString() ??
                                  '')
                            : (muestraData?['pprBr']?.toString() ?? '')),
                        softWrap: false,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(fontSize: 16),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 1,
                        child: Text(
                          _isFracciones(muestraData?['version'] as num?, grupo)
                              ? 'fracciones'
                              : 'ppr Br ',
                          textAlign: TextAlign.left,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10, color: Colors.white54),
                        ),
                      ),
                    ],
                  ),
                ),
                onTap: () async {
                  String? message = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditarMuestraAnalistaPage(
                        usuario: usuario,
                        aparato: aSnapshot.data!,
                        muestra: muestra,
                        eliminable: false,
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
        return Colors.deepOrangeAccent;
      case 2:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<Widget> groupByDate(List<DocumentSnapshot<Object?>> muestras) {
    Map<String, num> mapCount = {};
    for (var muestra in muestras) {
      final muestraData = muestra.data() as Map<String, dynamic>?;
      Timestamp? fechaHora = muestraData?['fechaHora'];
      String key = fechaHora != null
          ? DateFormat("yyyy/MM/dd").format(fechaHora.toDate())
          : '';
      num qt = mapCount[key] ?? 0;
      mapCount[key] = qt + 1;
    }
    List<Widget> retValue = [];
    mapCount.forEach((String key, num qt) {
      retValue.add(
        Card(
          elevation: 2,
          child: ListTile(
            title: Text(key, style: Theme.of(context).textTheme.titleLarge),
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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                  builder: (context) => ListadoMuestrasPage(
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
    final SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    return FutureBuilder<Usuario?>(
      future: securityBloc.getUser(),
      builder: (BuildContext context, AsyncSnapshot<Usuario?> snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const WaitingWidget();
        }
        final usuario = snapshot.data!;
        Query<Object?> query = FirebaseFirestore.instance
            .collection("analisis")
            .where("gestor", isEqualTo: usuario.gestor?.id)
            .where("estado", isEqualTo: _bottomSelectedIndex);
        if (widget.fechaSeleccionada == null) {
          query = query.orderBy("fechaHora", descending: true);
        } else {
          query = query.where(
            "fechaHora",
            isGreaterThanOrEqualTo: widget.fechaSeleccionada,
          );
          query = query.where(
            "fechaHora",
            isLessThan: widget.fechaSeleccionada!.add(const Duration(days: 1)),
          );
          query = query.orderBy("fechaHora", descending: true);
        }
        return Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            title: Text(
              widget.fechaSeleccionada != null
                  ? "Muestras \\${DateFormat("yyyy/MM/dd").format(widget.fechaSeleccionada!)}"
                  : "Muestras",
            ),
            actions: <Widget>[
              IconButton(
                icon: const Icon(FontAwesomeIcons.plus),
                onPressed: () async {
                  String? message = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ListadoAparatosPage(
                        usuario: usuario,
                        gestor: usuario.gestor!,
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
              ),
            ],
          ),
          body: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 5.0,
                  horizontal: 10.0,
                ),
                child: Stack(
                  fit: StackFit.loose,
                  children: <Widget>[
                    Hero(
                      tag: '${usuario.gestor?.id}Hero',
                      child: AutoSizeText(
                        (usuario.gestor?.data()
                                    as Map<String, dynamic>?)?['razonSocial']
                                ?.toString() ??
                            '',
                        softWrap: true,
                        textAlign: TextAlign.left,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 1,
                      child: Text(
                        (usuario.gestor?.data()
                                    as Map<String, dynamic>?)?['sede']
                                ?.toString() ??
                            '',
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              _bottomSelectedIndex >= 0
                  ? StreamBuilder<QuerySnapshot<Object?>>(
                      stream: query.snapshots(),
                      builder:
                          (
                            BuildContext abContext,
                            AsyncSnapshot<QuerySnapshot<Object?>> aSnapshot,
                          ) {
                            if (aSnapshot.hasData && aSnapshot.data != null) {
                              List<Widget> childrens;
                              if (widget.fechaSeleccionada == null) {
                                childrens = groupByDate(aSnapshot.data!.docs);
                              } else {
                                childrens = aSnapshot.data!.docs
                                    .map(
                                      (DocumentSnapshot<Object?> analisis) =>
                                          _buildMuestra(
                                            abContext,
                                            usuario,
                                            analisis,
                                          ),
                                    )
                                    .toList();
                              }
                              return GridView.extent(
                                shrinkWrap: true,
                                physics: const ScrollPhysics(),
                                maxCrossAxisExtent: 600,
                                childAspectRatio: 4.8,
                                children: childrens,
                              );
                            }
                            return LoadingWidget.withSpinKit(
                              color: Colors.blue,
                            );
                          },
                    )
                  : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _bottomSelectedIndex >= 0 ? _bottomSelectedIndex : 0,
            onTap: (int index) {
              setState(() {
                _bottomSelectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(FontAwesomeIcons.clock),
                label: 'Pendiente',
              ),
              BottomNavigationBarItem(
                icon: Icon(FontAwesomeIcons.hourglassHalf),
                label: 'En proceso',
              ),
              BottomNavigationBarItem(
                icon: Icon(FontAwesomeIcons.check),
                label: 'Completado',
              ),
            ],
          ),
        );
      },
    );
  }
}
