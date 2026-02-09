import 'package:araee/model/Usuario.dart';
import 'package:araee/widget/FirebaseTypeAheadField.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class EditarMuestraOperadorPage extends StatefulWidget {
  final Usuario? usuario;
  final DocumentSnapshot<Map<String, dynamic>>? muestra;
  final DocumentSnapshot<Map<String, dynamic>>? aparato;

  const EditarMuestraOperadorPage({
    super.key,
    this.usuario,
    this.muestra,
    this.aparato,
  });

  @override
  State<EditarMuestraOperadorPage> createState() =>
      _EditarMuestraOperadorState();
}

class _EditarMuestraOperadorState extends State<EditarMuestraOperadorPage> {
  final _formKey = GlobalKey<FormState>();
  String? _peso;
  String? _color;
  String? _estado;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.muestra != null) {
      _peso = widget.muestra!.data()?['peso']?.toString() ?? '';
      _color = widget.muestra!.data()?['color'] ?? '';
      _estado = widget.muestra!.data()?['estado'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: _isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.aparato?.data()?['nombre'] ?? 'Editar Muestra'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Aparato: ${widget.aparato?.data()?['nombre'] ?? ''}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: "Peso (kg)",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Ingrese el peso";
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _peso = value;
                  },
                  initialValue: _peso,
                ),
                const SizedBox(height: 16),
                FirebaseTypeAheadField(
                  coleccion: "color",
                  initialValue: _color,
                  onSaved: (value) {
                    _color = value;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Estado",
                    border: OutlineInputBorder(),
                  ),
                  value: _estado,
                  items: const [
                    DropdownMenuItem(value: 'LIBRE', child: Text('LIBRE')),
                    DropdownMenuItem(
                      value: 'SOSPECHOSO',
                      child: Text('SOSPECHOSO'),
                    ),
                    DropdownMenuItem(
                      value: 'CONTAMINADO',
                      child: Text('CONTAMINADO'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _estado = value;
                    });
                  },
                  onSaved: (value) {
                    _estado = value;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _guardarMuestra,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.secondary,
                        ),
                        child: Text(
                          "Guardar",
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _eliminarMuestra,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: Text(
                          "Eliminar",
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _guardarMuestra() async {
    if (_formKey.currentState?.validate() == true) {
      _formKey.currentState?.save();
      setState(() {
        _isLoading = true;
      });

      try {
        final peso = double.tryParse(_peso ?? '0') ?? 0.0;

        if (widget.muestra != null) {
          // Actualizar muestra existente
          await widget.muestra!.reference.update({
            'peso': peso,
            'color': _color,
            'estado': _estado,
            'fechaModificacion': FieldValue.serverTimestamp(),
          });
        } else {
          // Crear nueva muestra
          await FirebaseFirestore.instance.collection("analisis").add({
            'aparato': widget.aparato?.id,
            'peso': peso,
            'color': _color,
            'estado': _estado,
            'usuario': widget.usuario?.id,
            'fechaHora': FieldValue.serverTimestamp(),
          });
        }

        if (!mounted) return;
        Navigator.pop(context, "Muestra guardada correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al guardar: $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _eliminarMuestra() async {
    if (widget.muestra != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        await widget.muestra!.reference.delete();
        if (!mounted) return;
        Navigator.pop(context, "Muestra eliminada correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al eliminar: $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
