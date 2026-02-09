import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/widget/FirebaseTypeAheadField.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:araee/widget/ToastWidget.dart';

class EditarFraccionPage extends StatefulWidget {
  final DocumentSnapshot<Object?>? aparato;
  final DocumentSnapshot<Object?>? analisis;
  final DocumentSnapshot<Object?>? fraccion;
  final bool? eliminable;

  const EditarFraccionPage({
    super.key,
    this.aparato,
    this.analisis,
    this.fraccion,
    this.eliminable,
  });

  @override
  State<EditarFraccionPage> createState() => _EditarFraccionPageState();
}

class _EditarFraccionPageState extends State<EditarFraccionPage> {
  final _formKey = GlobalKey<FormState>();

  bool editable = true;

  final Map<String, dynamic> _fraccion = {};

  int deleteCount = 3;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.fraccion != null) {
      final data = widget.fraccion!.data() as Map<String, dynamic>?;
      _fraccion['color'] = data?['color'];
      _fraccion['plastico'] = data?['plastico'];
      _fraccion['pprBr'] = data?['pprBr'];
      _fraccion['incertidumbre'] = data?['incertidumbre'];
      _fraccion['peso'] = data?['peso'];
    }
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
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);

    final aparatoData = widget.aparato?.data() as Map<String, dynamic>?;
    final analisisData = widget.analisis?.data() as Map<String, dynamic>?;
    final fraccionData = widget.fraccion?.data() as Map<String, dynamic>?;

    String grupo = aparatoData?['grupos']?[analisisData?['color']] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(fraccionData?['id']?.toString() ?? 'Editar Fracción'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white,
        child: ModalProgressHUD(
          inAsyncCall: _saving,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Header con indicador de color del grupo
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _getColor(grupo).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getColor(grupo).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Indicador de color circular
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: _getColor(grupo),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _getColor(grupo).withOpacity(0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Grupo: ${grupo.isNotEmpty ? grupo : 'No definido'}',
                          style: TextStyle(
                            color: _getColor(grupo),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Campos del formulario optimizados
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: OutlineLabel(
                            textLabel: "Tipo de plástico *",
                            padding: 4,
                            child: FirebaseTypeAheadField(
                              canAdd: false,
                              initialValue: '${_fraccion['plastico'] ?? ''}',
                              coleccion: "plasticos",
                              validator: (String? value) {
                                if (value == null || value.isEmpty) {
                                  return 'Seleccione un valor';
                                }
                                return null;
                              },
                              onSaved: (String? value) {
                                _fraccion['plastico'] = value;
                              },
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: OutlineLabel(
                            textLabel: "Color *",
                            padding: 4,
                            child: DropdownButtonFormField<String>(
                              isDense: true,
                              value: _fraccion['color'],
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              items: const ["BLANCO", "NEGRO", "OTROS"].map((
                                String color,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: color,
                                  child: Text(color),
                                );
                              }).toList(),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingrese un valor';
                                }
                                return null;
                              },
                              onSaved: (String? value) {
                                _fraccion['color'] = value;
                              },
                              onChanged: (String? newValue) {
                                setState(() {
                                  _fraccion['color'] = newValue;
                                });
                              },
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: OutlineLabel(
                            textLabel: "Peso (g) *",
                            padding: 4,
                            child: TextFormField(
                              initialValue: '${_fraccion['peso'] ?? ''}',
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r"(\d+)([.]?\d*)?"),
                                ),
                              ],
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingrese un valor';
                                }
                                num? numValue = num.tryParse(value);
                                if (numValue == null) {
                                  return 'Ingrese un número válido';
                                }
                                if (numValue < 0) {
                                  return 'Ingrese un número válido';
                                }
                                return null;
                              },
                              onSaved: (String? value) {
                                _fraccion['peso'] = num.tryParse(value ?? '');
                              },
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    signed: false,
                                    decimal: true,
                                  ),
                              autofocus: true,
                            ),
                          ),
                        ),
                        FutureBuilder<bool>(
                          future: securityBloc.getPpmBr(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final ppmBr = snapshot.data;

                              if (ppmBr != true) {
                                return const SizedBox.shrink();
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: OutlineLabel(
                                  textLabel: "ppm (Br) *",
                                  padding: 4,
                                  child: TextFormField(
                                    initialValue: '${_fraccion['pprBr'] ?? ''}',
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r"(\d+)([.]?\d*)?"),
                                      ),
                                    ],
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Ingrese un valor';
                                      }
                                      num? numValue = num.tryParse(value);
                                      if (numValue == null) {
                                        return 'Ingrese un número válido';
                                      }
                                      return null;
                                    },
                                    onSaved: (String? value) {
                                      _fraccion['pprBr'] = num.tryParse(
                                        value ?? '',
                                      );
                                    },
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          signed: false,
                                          decimal: true,
                                        ),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botones mejorados
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF667eea),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            onPressed: _guardarFraccion,
                            child: const Text(
                              "Guardar",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.eliminable == true) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              onPressed: _eliminarFraccion,
                              child: const Text(
                                "Eliminar",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _guardarFraccion() async {
    if (_formKey.currentState?.validate() == true) {
      _formKey.currentState?.save();
      setState(() {
        _saving = true;
      });

      try {
        if (widget.fraccion != null) {
          await widget.fraccion!.reference.update(_fraccion);
        }
        Navigator.pop(context, "Fracción guardada correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al guardar: $e");
      } finally {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _eliminarFraccion() async {
    if (widget.fraccion != null) {
      setState(() {
        _saving = true;
      });

      try {
        await widget.fraccion!.reference.delete();
        Navigator.pop(context, "Fracción eliminada correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al eliminar: $e");
      } finally {
        setState(() {
          _saving = false;
        });
      }
    }
  }
}
