import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/widget/OutlineLabel.dart';
import 'package:flutter/material.dart';
import 'package:araee/widget/ToastWidget.dart';

class PasswordChangePage extends StatefulWidget {
  const PasswordChangePage({super.key});

  @override
  State<PasswordChangePage> createState() => _PasswordChangeState();
}

class _PasswordChangeState extends State<PasswordChangePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  String newPassword = '';
  String conPassword = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text("Cambio de clave")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 20.0),
          shrinkWrap: true,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Text(
                "Cambio de clave",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const Divider(),
            GridView.extent(
              shrinkWrap: true,
              physics: const ScrollPhysics(),
              maxCrossAxisExtent: 600,
              childAspectRatio: 4.6,
              children: <Widget>[
                OutlineLabel(
                  textLabel: "Nueva contraseña",
                  padding: 2.5,
                  child: TextFormField(
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingrese un valor';
                      }
                      return null;
                    },
                    onSaved: (String? value) {
                      newPassword = value ?? '';
                    },
                    autofocus: true,
                    keyboardType: TextInputType.text,
                    obscureText: true,
                  ),
                ),
                OutlineLabel(
                  textLabel: "Confirmar contraseña",
                  padding: 2.5,
                  child: TextFormField(
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingrese un valor';
                      }
                      return null;
                    },
                    onSaved: (String? value) {
                      conPassword = value ?? '';
                    },
                    keyboardType: TextInputType.text,
                    obscureText: true,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              child: Text(
                "Cambiar contraseña",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () async {
                if (_formKey.currentState?.validate() == true) {
                  _formKey.currentState?.save();
                  if (newPassword == conPassword) {
                    securityBloc
                        .updatePassword(newPassword)
                        .then((_) {
                          setState(() {
                            newPassword = "";
                            conPassword = "";
                          });
                          ToastWidget.showSuccess(
                            context,
                            "Su contraseña ha sido actualizada correctamente",
                            duration: const Duration(seconds: 5),
                          );
                          Future.delayed(const Duration(seconds: 5)).then((_) {
                            Navigator.of(context).pop();
                          });
                        })
                        .catchError((error) {
                          ToastWidget.showError(
                            context,
                            "Ocurrió un error inesperado en el cambio de contraseña: $error",
                            duration: const Duration(seconds: 5),
                          );
                        });
                  } else {
                    ToastWidget.showError(
                      context,
                      "La contraseña no coincide con la confirmación.",
                      duration: const Duration(seconds: 5),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
