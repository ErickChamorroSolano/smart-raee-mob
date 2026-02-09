import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FirebaseTypeAheadField extends StatefulWidget {
  final String? initialValue;
  final String coleccion;
  final bool canAdd;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;

  const FirebaseTypeAheadField({
    super.key,
    this.initialValue,
    required this.coleccion,
    this.canAdd = true,
    this.onSaved,
    this.validator,
  });

  @override
  State<FirebaseTypeAheadField> createState() => _FirebaseTypeAheadFieldState();
}

class _FirebaseTypeAheadFieldState extends State<FirebaseTypeAheadField> {
  final TextEditingController _typeAheadController = TextEditingController();
  final TextEditingController _dialogTextController = TextEditingController();
  bool isValidated = false;

  @override
  void initState() {
    _dialogTextController.text = widget.initialValue ?? '';
    _typeAheadController.text = widget.initialValue ?? '';
    isValidated = false;
    super.initState();
  }

  Future<void> _showAddDialog(BuildContext context) async {
    await showDialog<String>(
      context: context,
      builder: (BuildContext dContext) {
        return AlertDialog(
          title: const Text("Agregar al listado"),
          content: TextField(controller: _dialogTextController),
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(dContext).primaryColor,
              ),
              onPressed: () async {
                if (_dialogTextController.text.isNotEmpty) {
                  await FirebaseFirestore.instance
                      .collection(widget.coleccion)
                      .add({'nombre': _dialogTextController.text});
                  setState(() {
                    _typeAheadController.text = _dialogTextController.text;
                    _dialogTextController.text = '';
                  });
                }
                Navigator.of(dContext).pop();
              },
              child: Text(
                "Guardar",
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            ElevatedButton(
              child: Text(
                "Cancelar",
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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(widget.coleccion)
          .orderBy("nombre")
          .snapshots(),
      builder:
          (
            BuildContext cContext,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> cSnapshot,
          ) {
            if (cSnapshot.hasData && cSnapshot.data != null) {
              String? value = (_typeAheadController.value.text.isEmpty)
                  ? null
                  : _typeAheadController.text;
              if (!isValidated) {
                if (cSnapshot.data!.docs
                        .where((item) => item['nombre'] == value)
                        .length !=
                    1) {
                  value = null;
                }
                isValidated = true;
              }
              DropdownButtonFormField<String> dropDownField =
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      errorStyle: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.red),
                    ),
                    isDense: true,
                    value: value,
                    items: cSnapshot.data!.docs.map((documentSnapshot) {
                      return DropdownMenuItem<String>(
                        value: documentSnapshot['nombre'],
                        child: Text(documentSnapshot['nombre'], softWrap: true),
                      );
                    }).toList(),
                    validator: (String? value) {
                      if (widget.validator != null) {
                        return widget.validator!(value);
                      }
                      return null;
                    },
                    onSaved: (String? value) {
                      if (widget.onSaved != null) {
                        widget.onSaved!(value);
                      }
                    },
                    onChanged: (String? newValue) {
                      setState(() {
                        _typeAheadController.text = newValue ?? '';
                      });
                    },
                  );
              if (widget.canAdd) {
                return Stack(
                  fit: StackFit.loose,
                  children: <Widget>[
                    dropDownField,
                    Positioned(
                      right: -10,
                      bottom: 16,
                      child: IconButton(
                        icon: const Icon(FontAwesomeIcons.plus, size: 24.0),
                        onPressed: () {
                          _showAddDialog(cContext);
                        },
                      ),
                    ),
                  ],
                );
              } else {
                return dropDownField;
              }
            }
            return SpinKitThreeBounce(color: Theme.of(context).primaryColor);
          },
    );
  }
}
