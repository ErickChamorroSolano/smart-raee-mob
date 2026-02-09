import 'package:araee/model/Usuario.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'editar_conteo_aparatos.dart';

class ConsultarConteoAparatosPage extends StatelessWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> aparato;
  final DocumentSnapshot<Object?> conteo;

  const ConsultarConteoAparatosPage({
    super.key,
    required this.usuario,
    required this.aparato,
    required this.conteo,
  });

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
    final aparatoData = aparato.data() as Map<String, dynamic>?;
    final conteoData = conteo.data() as Map<String, dynamic>?;
    final grupos = aparatoData?['grupos'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(title: const Text("Consultar conteo")),
      backgroundColor: _getColor(grupos?[conteoData?['color']] ?? ''),
      body: ListView(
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
              _buildInfoCard(
                context,
                "Color",
                conteoData?['color']?.toString() ?? '',
              ),
              _buildInfoCard(
                context,
                "Grupo",
                grupos?[conteoData?['color']]?.toString() ?? '',
              ),
            ],
          ),
          const Divider(),
          GridView.extent(
            shrinkWrap: true,
            maxCrossAxisExtent: 600,
            childAspectRatio: 4.6,
            children: <Widget>[
              _buildInfoCard(
                context,
                "Cantidad",
                '${conteoData?['cantidad'] ?? ''}',
              ),
              const Divider(),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
            ),
            child: AutoSizeText(
              "Actualizar",
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(color: Colors.white),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditarConteoAparatosPage(
                    usuario: usuario,
                    aparato: aparato,
                    conteo: conteo,
                  ),
                ),
              );
              Navigator.of(context).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
            ),
            child: AutoSizeText(
              "Volver",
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
    );
  }
}
