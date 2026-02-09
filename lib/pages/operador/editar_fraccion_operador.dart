import 'package:araee/widget/FirebaseTypeAheadField.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:random_color/random_color.dart';

class EditarFraccionPage extends StatefulWidget {
  final DocumentSnapshot<Object?>? aparato;
  final DocumentSnapshot<Object?>? analisis;
  final DocumentSnapshot<Object?>? fraccion;

  const EditarFraccionPage({
    super.key,
    this.aparato,
    this.analisis,
    this.fraccion,
  });

  @override
  State<EditarFraccionPage> createState() => _EditarFraccionPageState();
}

class _EditarFraccionPageState extends State<EditarFraccionPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _fraccion = {};
  final RandomColor _randomColor = RandomColor();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.fraccion != null) {
      final data = widget.fraccion!.data() as Map<String, dynamic>?;
      _fraccion['color'] = data?['color'];
      _fraccion['plastico'] = data?['plastico'];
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
    final aparatoData = widget.aparato?.data() as Map<String, dynamic>?;
    final analisisData = widget.analisis?.data() as Map<String, dynamic>?;
    final fraccionData = widget.fraccion?.data() as Map<String, dynamic>?;
    String grupo = aparatoData?['grupos']?[analisisData?['color']] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(fraccionData?['id']?.toString() ?? 'Editar Fracción'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ModalProgressHUD(
          inAsyncCall: _saving,
          color: _randomColor.randomColor(),
          progressIndicator: SpinKitWave(
            color: _randomColor.randomColor(),
            size: 75,
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        // Header con información del grupo
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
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
                              Icon(
                                Icons.category,
                                color: _getColor(grupo),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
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

                        // Campos del formulario
                        GridView.extent(
                          shrinkWrap: true,
                          physics: const ScrollPhysics(),
                          maxCrossAxisExtent: 600,
                          childAspectRatio: 4.6,
                          children: <Widget>[
                            OutlineLabel(
                              textLabel: "Tipo de plástico",
                              padding: 2.5,
                              child: FirebaseTypeAheadField(
                                canAdd: false,
                                initialValue: '${_fraccion['plastico'] ?? ''}',
                                coleccion: "plasticos",
                                validator: (String? value) {
                                  return null;
                                },
                                onSaved: (String? value) {
                                  _fraccion['plastico'] = value;
                                },
                              ),
                            ),
                            OutlineLabel(
                              textLabel: "Color",
                              padding: 2.5,
                              child: DropdownButtonFormField<String>(
                                isDense: true,
                                value: _fraccion['color'],
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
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
                            OutlineLabel(
                              textLabel: "Peso (g)",
                              padding: 2.5,
                              child: TextFormField(
                                initialValue: '${_fraccion['peso'] ?? ''}',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r"(\d+)([.]?\d*)?"),
                                  ),
                                ],
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return null;
                                  }
                                  num? numValue = num.tryParse(value);
                                  if (numValue == null) {
                                    return 'Ingrese un número valido';
                                  }
                                  if (numValue < 0) {
                                    return 'Ingrese un número valido';
                                  }
                                  return null;
                                },
                                onSaved: (String? value) {
                                  _fraccion['peso'] = num.tryParse(value ?? '');
                                },
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: false,
                                      decimal: false,
                                    ),
                                autofocus: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Botón de guardar mejorado
                        SizedBox(
                          width: double.infinity,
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
                            child: const Text(
                              "Guardar Fracción",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () async {
                              if (_formKey.currentState?.validate() == true) {
                                setState(() {
                                  _saving = true;
                                });
                                _formKey.currentState?.save();
                                if (widget.fraccion != null) {
                                  await widget.fraccion!.reference.update(
                                    _fraccion,
                                  );
                                }
                                Navigator.of(context).pop(
                                  "Se han almacenado los datos de la fracción",
                                );
                                setState(() {
                                  _saving = false;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
