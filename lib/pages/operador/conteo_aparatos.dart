import 'dart:math';

import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/listado_muestras.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:random_color/random_color.dart';
import 'package:araee/widget/ToastWidget.dart';

class ConteoAparatosPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> gestor;
  final DocumentSnapshot<Object?> aparato;
  final String color;
  final String numeroSeguimiento;
  final Random random = Random();

  ConteoAparatosPage({
    super.key,
    required this.usuario,
    required this.gestor,
    required this.aparato,
    required this.color,
    required this.numeroSeguimiento,
  });

  @override
  State<ConteoAparatosPage> createState() => _ConteoAparatosPageState();
}

class _ConteoAparatosPageState extends State<ConteoAparatosPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final HttpsCallable getSampleId = FirebaseFunctions.instance.httpsCallable(
    'getSampleId',
  );
  final RandomColor _randomColor = RandomColor();
  int _sliderValue = 1;
  bool _saving = false;
  num _totalMuestras = 0;

  @override
  void initState() {
    super.initState();
    _loadTotalMuestras();
  }

  Future<void> _loadTotalMuestras() async {
    final aparatoData = widget.aparato.data() as Map<String, dynamic>?;
    if (aparatoData != null) {
      final muestrasDoc = await widget.aparato.reference
          .collection("muestras")
          .doc(widget.color)
          .get();
      setState(() {
        _totalMuestras = muestrasDoc.exists
            ? (muestrasDoc.data()?['totalMuestras'] ?? 0)
            : 0;
      });
    }
  }

  num _getSample() {
    return ((1 / 300) + (9 / (300 * (_totalMuestras + 1))));
  }

  Color _getColor(String grupo) {
    switch (grupo) {
      case 'LIBRE':
        return Colors.green;
      case 'SOSPECHOSO':
        return Colors.blue;
      case 'CONTAMINADO':
        return Colors.red;
      default:
        print("Llego un valor raro: $grupo");
        return Colors.grey;
    }
  }

  Future<void> _showSampleDialog(
    BuildContext context,
    String conteo,
    int numeroMuestras,
  ) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dContext) {
        return AlertDialog(
          title: Text(
            "Muestreo",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          content: Text(
            'Recuerde que debe separar $numeroMuestras muestra${numeroMuestras > 1 ? 's' : ''}',
            style: Theme.of(context).textTheme.headlineMedium,
            softWrap: true,
          ),
          actions: <Widget>[
            ElevatedButton(
              child: Text(
                "Ver muestras",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListadoMuestrasPage(
                      usuario: widget.usuario,
                      gestor: widget.gestor,
                      aparato: widget.aparato,
                      color: widget.color,
                      numeroSeguimiento: widget.numeroSeguimiento,
                      conteo: null,
                    ),
                  ),
                );
                Navigator.of(dContext).pop();
              },
            ),
            ElevatedButton(
              child: Text(
                "Seguir contando",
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

  Widget _buildInfoCard(BuildContext context, String label, String value) {
    return Card(
      elevation: 5.0,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 10,
            top: 5,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Positioned(
            right: 10.0,
            bottom: 3.0,
            left: 0,
            top: 18,
            child: AutoSizeText(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.right,
              maxLines: 1,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aparatoData = widget.aparato.data() as Map<String, dynamic>?;
    final grupos = aparatoData?['grupos'] as Map<String, dynamic>?;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text("Ingrese la cantidad")),
      backgroundColor: _getColor(grupos?[widget.color] ?? ''),
      body: ModalProgressHUD(
        inAsyncCall: _saving,
        color: _randomColor.randomColor(),
        progressIndicator: SpinKitWave(
          color: _randomColor.randomColor(),
          size: 75,
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(15.0),
            shrinkWrap: true,
            children: <Widget>[
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: AutoSizeText(
                    aparatoData?['nombre']?.toString() ?? '',
                    maxLines: 1,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const Divider(),
              GridView.extent(
                shrinkWrap: true,
                maxCrossAxisExtent: 600,
                childAspectRatio: 5,
                children: <Widget>[
                  _buildInfoCard(context, "Color", widget.color),
                  _buildInfoCard(
                    context,
                    "Grupo",
                    grupos?[widget.color]?.toString() ?? '',
                  ),
                ],
              ),
              const Divider(),
              GridView.extent(
                shrinkWrap: true,
                maxCrossAxisExtent: 600,
                childAspectRatio: 4.6,
                children: <Widget>[
                  OutlineLabel(
                    textLabel: "Cantidad *",
                    child: TextFormField(
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingrese la cantidad';
                        }
                        int? cantidad = int.tryParse(value);
                        if (cantidad == null) {
                          return 'La cantidad no es valida';
                        }
                        if (cantidad <= 0) {
                          return 'La cantidad debe ser positiva';
                        }
                        if (cantidad > 500) {
                          return 'Debe reportar la cantidad en varios conteos';
                        }
                        return null;
                      },
                      onSaved: (String? value) {
                        if (value != null) {
                          _sliderValue = int.parse(value);
                        }
                      },
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: false,
                        decimal: false,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              const Divider(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                ),
                child: AutoSizeText(
                  "Contar",
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                onPressed: () async {
                  if (_formKey.currentState?.validate() != true) {
                    return;
                  }
                  setState(() {
                    _saving = true;
                  });
                  _formKey.currentState?.save();

                  num prioridad = _getSample();
                  print("prioridad: $prioridad");
                  int muestras = 0;
                  num sample;
                  for (var index = 0; index < _sliderValue; index++) {
                    sample = widget.random.nextDouble();
                    print("prioridad: $prioridad -- sample -- $sample");
                    muestras += (sample <= prioridad ? 1 : 0);
                  }

                  DocumentReference<Map<String, dynamic>> docRef =
                      FirebaseFirestore.instance.collection("conteo").doc();
                  try {
                    num count = 0;
                    if (muestras > 0) {
                      HttpsCallableResult result = await getSampleId
                          .call(<String, dynamic>{
                            'aparato': widget.aparato.id,
                            'color': widget.color,
                            'count': muestras,
                          });
                      count = result.data;
                    }

                    WriteBatch batch = FirebaseFirestore.instance.batch();
                    DateTime nowDateTime = DateTime.now();
                    String numeroManifiesto =
                        widget.numeroSeguimiento.isNotEmpty
                        ? widget.numeroSeguimiento
                        : '${nowDateTime.year}-${nowDateTime.month}-${nowDateTime.day}';

                    print(
                      "conteo :: gestor ${widget.gestor.id} :: ${docRef.id} :: $numeroManifiesto",
                    );

                    batch.set(docRef, {
                      'gestor': widget.gestor.id,
                      'numeroManifiesto': numeroManifiesto,
                      'usuario': widget.usuario.id,
                      'aparato': widget.aparato.id,
                      'color': widget.color,
                      'cantidad': _sliderValue,
                      'muestras': muestras,
                      'fechaHora': DateTime.now(),
                    });

                    if (muestras > 0) {
                      for (var index = 0; index < muestras; index++) {
                        DocumentReference<Map<String, dynamic>> aref =
                            FirebaseFirestore.instance
                                .collection("analisis")
                                .doc();
                        print(
                          "Agregando analisis ... $index de $muestras ${aref.id}",
                        );

                        final codigo = aparatoData?['codigo']?.toString() ?? '';
                        batch.set(aref, {
                          'id':
                              '$codigo-${widget.color.substring(0, 3)}-${count + index}',
                          'gestor': widget.gestor.id,
                          'numeroManifiesto': numeroManifiesto,
                          'usuario': widget.usuario.id,
                          'aparato': widget.aparato.id,
                          'color': widget.color,
                          'conteo': docRef.id,
                          'version': 3,
                          'estado': 0,
                          'fechaHora': DateTime.now().add(
                            Duration(milliseconds: index),
                          ),
                        });
                      }
                    }

                    await batch.commit();
                    setState(() {
                      _saving = false;
                    });

                    String message;
                    if (muestras > 0) {
                      message =
                          "Ha agregado $_sliderValue elementos de tipo ${aparatoData?['nombre']} y debe separar $muestras para analisis";
                      await _showSampleDialog(context, docRef.id, muestras);
                    } else {
                      message =
                          "Ha agregado $_sliderValue elementos de tipo ${aparatoData?['nombre']}";
                    }
                    Navigator.of(context).pop(message);
                  } catch (error) {
                    print("Error $error");
                    setState(() {
                      _saving = false;
                    });
                    ToastWidget.showError(
                      context,
                      "Ocurrió un error inesperado, intente nuevamente.\nSi el problema persiste contacte al administrador copiando el siguiente código de error: $error",
                      duration: const Duration(seconds: 3),
                    );
                  }
                },
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                ),
                child: AutoSizeText(
                  "Cancelar",
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
