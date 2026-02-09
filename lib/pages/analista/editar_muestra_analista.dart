import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/listado_fracciones.dart';
import 'package:araee/widget/FirebaseTypeAheadField.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class EditarMuestraAnalistaPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> aparato;
  final DocumentSnapshot<Object?> muestra;
  final bool eliminable;

  const EditarMuestraAnalistaPage({
    super.key,
    required this.usuario,
    required this.aparato,
    required this.muestra,
    this.eliminable = true,
  });

  @override
  State<EditarMuestraAnalistaPage> createState() =>
      _EditarMuestraAnalistaState();
}

class _EditarMuestraAnalistaState extends State<EditarMuestraAnalistaPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final Map<String, dynamic> _muestra = <String, dynamic>{};
  int deleteCount = 3;
  bool _saving = false;

  @override
  void initState() {
    final muestraData = widget.muestra.data() as Map<String, dynamic>?;
    _muestra["marca"] = muestraData?['marca'];
    _muestra["pais"] = muestraData?['pais'];
    _muestra["anio"] = muestraData?['anio'];
    _muestra["peso"] = muestraData?['peso'];
    _muestra["pprBr"] = muestraData?['pprBr'];
    _muestra["estado"] = muestraData?['estado'];
    super.initState();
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
        return Colors.grey;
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

  Widget _buildIdCard(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 60, // Altura fija para evitar error de layout
        child: Stack(
          children: <Widget>[
            const Positioned(left: 10, top: 5, child: Text("# Muestra")),
            Positioned(
              right: 10.0,
              bottom: 3.0,
              left: 0,
              top: 18,
              child: StreamBuilder<DocumentSnapshot<Object?>>(
                stream: widget.muestra.reference.snapshots(),
                builder:
                    (
                      BuildContext mContext,
                      AsyncSnapshot<DocumentSnapshot<Object?>> mSnapshot,
                    ) {
                      if (mSnapshot.hasData && mSnapshot.data != null) {
                        final data =
                            mSnapshot.data!.data() as Map<String, dynamic>?;
                        return AutoSizeText(
                          "${data?['id'] ?? ''}",
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          softWrap: true,
                        );
                      }
                      return const Text("Cargando...");
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildLegacyFields(
    List<Widget> beforeList,
    BuildContext context,
    List<Widget> afterList,
  ) {
    List<Widget> retValue = <Widget>[];
    retValue.addAll(beforeList);
    final muestraData = widget.muestra.data() as Map<String, dynamic>?;
    if ((muestraData?['version'] as num?) != 3) {
      retValue.add(
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: OutlineLabel(
            textLabel: "Marca *",
            padding: 2.5,
            child: FirebaseTypeAheadField(
              canAdd: false,
              coleccion: "marcas",
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return "Seleccione una marca";
                }
                return null;
              },
              initialValue: _muestra['marca']?.toString() ?? '',
              onSaved: (String? value) {
                _muestra['marca'] = value;
              },
            ),
          ),
        ),
      );
      retValue.add(
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: OutlineLabel(
            textLabel: "País de fabricación *",
            padding: 2.5,
            child: FirebaseTypeAheadField(
              canAdd: false,
              coleccion: "paises",
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return "Seleccione un país";
                }
                return null;
              },
              initialValue: _muestra['pais']?.toString() ?? '',
              onSaved: (String? value) {
                _muestra['pais'] = value;
              },
            ),
          ),
        ),
      );
      retValue.add(
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: OutlineLabel(
            textLabel: "Año *",
            padding: 5.0,
            child: TextFormField(
              validator: (String? value) {
                num? numValue = num.tryParse(value ?? '');
                if (numValue == null) {
                  return 'Ingrese un número valido';
                }
                if (numValue != 0 && numValue < 1900) {
                  return 'Ingrese un año que sea valido';
                }
                if (numValue > DateTime.now().year) {
                  return 'Ingrese un año valido que no sea en el futuro';
                }
                return null;
              },
              initialValue: "${_muestra['anio'] ?? ''}",
              onSaved: (String? value) {
                _muestra['anio'] = num.tryParse(value ?? '');
              },
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
        ),
      );
      retValue.add(
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: OutlineLabel(
            textLabel: "Peso (kg) *",
            padding: 5.0,
            child: TextFormField(
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Ingrese el peso';
                }
                num? numValue = num.tryParse(value);
                if (numValue == null || numValue <= 0) {
                  return 'Ingrese un peso valido';
                }
                return null;
              },
              initialValue: "${_muestra['peso'] ?? ''}",
              onSaved: (String? value) {
                _muestra['peso'] = num.tryParse(value ?? '');
              },
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
        ),
      );
      retValue.add(
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: OutlineLabel(
            textLabel: "PPR Br *",
            padding: 5.0,
            child: TextFormField(
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Ingrese el PPR Br';
                }
                num? numValue = num.tryParse(value);
                if (numValue == null || numValue < 0) {
                  return 'Ingrese un PPR Br valido';
                }
                return null;
              },
              initialValue: "${_muestra['pprBr'] ?? ''}",
              onSaved: (String? value) {
                _muestra['pprBr'] = num.tryParse(value ?? '');
              },
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
        ),
      );
    }
    retValue.addAll(afterList);
    return retValue;
  }

  @override
  Widget build(BuildContext context) {
    final aparatoData = widget.aparato.data() as Map<String, dynamic>?;
    final muestraData = widget.muestra.data() as Map<String, dynamic>?;
    final grupo = aparatoData?['grupos']?[muestraData?['color']]?.toString();

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text("Editar muestra")),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(10.0),
              shrinkWrap: true,
              children: <Widget>[
                _buildIdCard(context),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    title: Text(
                      aparatoData?['nombre']?.toString() ?? '',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    subtitle: Text(
                      "Color: ${muestraData?['color']?.toString() ?? ''}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    trailing: Container(
                      width: 60,
                      height: 40,
                      color: _getColor(grupo),
                      child: Center(
                        child: Text(
                          grupo ?? '',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ..._buildLegacyFields(<Widget>[], context, <Widget>[
                  if (_isFracciones(muestraData?['version'] as num?, grupo))
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 8, bottom: 4),
                            child: Text(
                              "Fracciones",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          ElevatedButton(
                            child: const Text("Ver fracciones"),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ListadoFraccionesPage(
                                    usuario: widget.usuario,
                                    aparato: widget.aparato,
                                    muestra: widget.muestra,
                                    eliminable: widget.eliminable,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                ]),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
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
                          await widget.muestra.reference.set({
                            "marca": _muestra['marca'],
                            "pais": _muestra['pais'],
                            "anio": _muestra['anio'],
                            "peso": _muestra['peso'],
                            "pprBr": _muestra['pprBr'],
                          }, SetOptions(merge: true));
                          setState(() {
                            _saving = false;
                          });
                          if (!mounted) return;
                          ToastWidget.showSuccess(
                            context,
                            "Muestra actualizada correctamente",
                            duration: const Duration(seconds: 3),
                          );
                        },
                  child: Text(
                    "Guardar",
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
                if (widget.eliminable) ...[
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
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
                            await widget.muestra.reference.set({
                              "estado": 3,
                            }, SetOptions(merge: true));
                            setState(() {
                              _saving = false;
                            });
                            if (!mounted) return;
                            ToastWidget.showSuccess(
                              context,
                              "Muestra eliminada correctamente",
                              duration: const Duration(seconds: 3),
                            );
                          },
                    child: Text(
                      "Eliminar muestra",
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                  onPressed: _saving
                      ? null
                      : () {
                          if (!mounted) return;
                          Navigator.of(context).pop();
                        },
                  child: Text(
                    "Cancelar",
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: Colors.white),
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
