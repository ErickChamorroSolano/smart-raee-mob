import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/operador/conteo_aparatos.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ListadoColoresPage extends StatefulWidget {
  final Usuario? usuario;
  final DocumentSnapshot<Object?>? gestor;
  final DocumentSnapshot<Object?>? aparato;
  final String? numeroSeguimiento;

  const ListadoColoresPage({
    super.key,
    this.usuario,
    this.gestor,
    this.aparato,
    this.numeroSeguimiento,
  });

  @override
  State<ListadoColoresPage> createState() => _ListadoColoresPageState();
}

class _ListadoColoresPageState extends State<ListadoColoresPage> {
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

  Widget _buildAparato(BuildContext context, String color) {
    final aparatoData = widget.aparato?.data() as Map<String, dynamic>?;
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: RawMaterialButton(
        elevation: 5.0,
        fillColor: _getColor(aparatoData?['grupos']?[color] ?? ''),
        splashColor: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(
            color,
            maxLines: 1,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        onPressed: () async {
          String? message = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ConteoAparatosPage(
                usuario: widget.usuario!,
                gestor: widget.gestor!,
                aparato: widget.aparato!,
                color: color,
                numeroSeguimiento: widget.numeroSeguimiento!,
              ),
            ),
          );
          Navigator.of(context).pop(message);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aparatoData = widget.aparato?.data() as Map<String, dynamic>?;
    return Scaffold(
      appBar: AppBar(title: const Text("Seleccione el color")),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Hero(
                tag: '${widget.aparato?.id}Hero',
                child: AutoSizeText(
                  aparatoData?['nombre'] ?? '',
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ),
          ),
          GridView.extent(
            shrinkWrap: true,
            maxCrossAxisExtent: 600,
            childAspectRatio: 5,
            children: <Widget>[
              _buildAparato(context, "BLANCO"),
              _buildAparato(context, "NEGRO"),
              _buildAparato(context, "OTROS"),
            ],
          ),
        ],
      ),
    );
  }
}
