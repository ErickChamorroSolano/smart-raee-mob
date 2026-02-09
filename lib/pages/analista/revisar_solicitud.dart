import 'package:araee/model/Usuario.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class RevisarSolicitudPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> solicitud;

  const RevisarSolicitudPage({
    super.key,
    required this.usuario,
    required this.solicitud,
  });

  @override
  State<RevisarSolicitudPage> createState() => _RevisarSolicitudPageState();
}

class _RevisarSolicitudPageState extends State<RevisarSolicitudPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  String _codigo = "";
  String _nombre = "";
  String _equivalente = "";
  bool _saving = false;

  Future<bool> _showRejectDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext dContext) {
            return StatefulBuilder(
              builder: (sbContext, setState2) {
                final solicitudData =
                    widget.solicitud.data() as Map<String, dynamic>?;
                return AlertDialog(
                  title: Text(
                    "Rechazar solicitud",
                    style: Theme.of(sbContext).textTheme.headlineMedium,
                  ),
                  content: Form(
                    key: _formKey2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'Para rechazar la solicitud de nuevo raee "${solicitudData?['nombre'] ?? ''}", selecciona el raee equivalente.',
                          style: Theme.of(sbContext).textTheme.bodyMedium,
                          textAlign: TextAlign.justify,
                          softWrap: true,
                        ),
                        const Divider(),
                        FutureBuilder<QuerySnapshot<Object?>>(
                          future: FirebaseFirestore.instance
                              .collection("aparato")
                              .orderBy("nombre")
                              .get(),
                          builder:
                              (
                                BuildContext abContext,
                                AsyncSnapshot<QuerySnapshot<Object?>> aSnapshot,
                              ) {
                                if (aSnapshot.hasData &&
                                    aSnapshot.data != null) {
                                  return DropdownButtonFormField<String>(
                                    isDense: true,
                                    value: _equivalente.isEmpty
                                        ? null
                                        : _equivalente,
                                    items: aSnapshot.data!.docs.map((
                                      DocumentSnapshot<Object?> aparato,
                                    ) {
                                      final aparatoData =
                                          aparato.data()
                                              as Map<String, dynamic>?;
                                      return DropdownMenuItem<String>(
                                        value:
                                            aparatoData?['nombre']
                                                ?.toString() ??
                                            '',
                                        child: Text(
                                          aparatoData?['nombre']?.toString() ??
                                              '',
                                        ),
                                      );
                                    }).toList(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'seleccione un valor';
                                      }
                                      return null;
                                    },
                                    onSaved: (String? newValue) {
                                      setState2(() {
                                        _equivalente = newValue ?? '';
                                      });
                                    },
                                    onChanged: (String? newValue) {
                                      setState2(() {
                                        _equivalente = newValue ?? '';
                                      });
                                    },
                                  );
                                }
                                return const Text("...");
                              },
                        ),
                      ],
                    ),
                  ),
                  actions: <Widget>[
                    ElevatedButton(
                      child: Text(
                        "Rechazar",
                        style: Theme.of(sbContext).textTheme.labelLarge,
                      ),
                      onPressed: () {
                        if (_formKey2.currentState?.validate() != true) {
                          return;
                        }
                        _formKey2.currentState?.save();
                        Navigator.of(sbContext).pop(true);
                      },
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          sbContext,
                        ).colorScheme.secondary,
                      ),
                      child: Text(
                        "Cancelar",
                        style: Theme.of(sbContext).textTheme.labelLarge,
                      ),
                      onPressed: () {
                        Navigator.of(sbContext).pop(false);
                      },
                    ),
                  ],
                );
              },
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final solicitudData = widget.solicitud.data() as Map<String, dynamic>?;
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text("Revisar solicitud")),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(10.0),
              shrinkWrap: true,
              children: <Widget>[
                GridView.extent(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  maxCrossAxisExtent: 600,
                  childAspectRatio: 4.6,
                  children: <Widget>[
                    OutlineLabel(
                      textLabel: "Código *",
                      child: TextFormField(
                        validator: (value) {
                          if (value?.trim().isEmpty ?? true) {
                            return 'Ingrese el código';
                          } else if ((value?.length ?? 0) > 5) {
                            return 'El código debe tener maximo 5 caracteres';
                          }
                          return null;
                        },
                        onSaved: (String? value) {
                          _codigo = value?.trim().toUpperCase() ?? '';
                        },
                        autofocus: false,
                        keyboardType: TextInputType.text,
                      ),
                    ),
                    OutlineLabel(
                      textLabel: "Nombre *",
                      child: TextFormField(
                        initialValue:
                            solicitudData?['nombre']?.toString() ?? '',
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Ingrese el nombre';
                          }
                          return null;
                        },
                        onSaved: (String? value) {
                          _nombre = value ?? '';
                        },
                        autofocus: false,
                        keyboardType: TextInputType.text,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    elevation: 5,
                  ),
                  onPressed: _saving
                      ? null
                      : () async {
                          if (_formKey.currentState?.validate() != true) {
                            return;
                          }
                          setState(() {
                            _saving = true;
                          });
                          _formKey.currentState?.save();
                          await widget.solicitud.reference.set({
                            "aprueba": widget.usuario.id,
                            "fechaHoraSolucion": DateTime.now(),
                            "nombre": _nombre,
                            "estado": "aprobada",
                          }, SetOptions(merge: true));
                          await FirebaseFirestore.instance
                              .collection("aparato")
                              .add({
                                "codigo": _codigo,
                                "nombre": _nombre,
                                "grupos": {
                                  "BLANCO": "SOSPECHOSO",
                                  "NEGRO": "SOSPECHOSO",
                                  "OTROS": "SOSPECHOSO",
                                },
                              });
                          setState(() {
                            _saving = false;
                          });
                          const message =
                              "Se ha aceptado la solicitud de adición de nuevo raee";
                          Navigator.of(context).pop(message);
                        },
                  child: AutoSizeText(
                    "Aceptar solicitud",
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    elevation: 5,
                  ),
                  onPressed: _saving
                      ? null
                      : () async {
                          if (await _showRejectDialog(context)) {
                            setState(() {
                              _saving = true;
                            });
                            await widget.solicitud.reference.set({
                              "aprueba": widget.usuario.id,
                              "fechaHoraSolucion": DateTime.now(),
                              "equivalente": _equivalente,
                              "estado": "rechazada",
                            }, SetOptions(merge: true));
                            setState(() {
                              _saving = false;
                            });
                            const message =
                                "Se ha rechazado la solicitud de adición de nuevo raee";
                            Navigator.of(context).pop(message);
                          }
                        },
                  child: AutoSizeText(
                    "Rechazar",
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          if (_saving)
            Container(
              color: Colors.black54,
              child: const Center(
                child: SpinKitWave(color: Colors.white, size: 75),
              ),
            ),
        ],
      ),
    );
  }
}
