import 'package:araee/model/Usuario.dart';
import 'package:araee/widget/FirebaseTypeAheadField.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:araee/widget/ToastWidget.dart';

class NuevaCategoriaPage extends StatefulWidget {
  final Usuario? usuario;
  final DocumentSnapshot<Object?>? gestor;

  const NuevaCategoriaPage({super.key, this.usuario, this.gestor});

  @override
  State<NuevaCategoriaPage> createState() => _NuevoAparatoPageState();
}

class _NuevoAparatoPageState extends State<NuevaCategoriaPage> {
  final _formKey = GlobalKey<FormState>();
  String? _nombre;
  String? _categoria;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: _isLoading,
      child: Scaffold(
        appBar: AppBar(title: const Text("Nueva Categoría")),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: "Nombre del aparato",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Ingrese el nombre del aparato";
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _nombre = value;
                  },
                ),
                const SizedBox(height: 16),
                FirebaseTypeAheadField(
                  coleccion: "categoria",
                  onSaved: (value) {
                    _categoria = value;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _guardarAparato,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                  child: Text(
                    "Guardar",
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _solicitarAparato,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                  child: Text(
                    "Solicitar nuevo RAEE",
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _guardarAparato() async {
    if (_formKey.currentState?.validate() == true) {
      _formKey.currentState?.save();
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseFirestore.instance.collection("aparato").add({
          'nombre': _nombre,
          'categoria': _categoria,
          'gestor': widget.gestor?.id,
        });

        Navigator.pop(context, "Aparato guardado correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al guardar: $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _solicitarAparato() async {
    if (_formKey.currentState?.validate() == true) {
      _formKey.currentState?.save();
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseFirestore.instance.collection("solicitudes").add({
          'nombre': _nombre,
          'categoria': _categoria,
          'gestor': widget.gestor?.id,
          'solicita': widget.usuario?.id,
          'fechaHora': FieldValue.serverTimestamp(),
          'estado': 'pendiente',
        });

        Navigator.pop(context, "Solicitud enviada correctamente");
      } catch (e) {
        ToastWidget.showError(context, "Error al enviar solicitud: $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
