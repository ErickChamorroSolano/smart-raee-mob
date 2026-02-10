import 'package:araee/services/categoria_services.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../model/aparato.dart';
import '../../services/aparato_service.dart';
import '../../widget/grupo_popup.dart';

class AparatoListPage extends StatefulWidget {
  const AparatoListPage({super.key});

  @override
  State<AparatoListPage> createState() => _AparatoListPageState();
}

class _AparatoListPageState extends State<AparatoListPage> {
  final AparatoService _service = AparatoService();
  final CategoriaService _categoriaService = CategoriaService();
  
  String _filtro = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta RAEE'),
      ),
      body: Column(
        children: [
          _buscador(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _service.streamAparatos(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error al cargar aparatos'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final aparatos = snapshot.data!.docs
                  .map((e) => Aparato.fromFirestore(e))
                  .where((a) => a.nombre
                      .toLowerCase()
                      .contains(_filtro.toLowerCase()))
                  .toList();

                return ListView.builder(
                  itemCount: aparatos.length,
                  itemBuilder: (_, index) =>
                      _itemAparato(aparatos[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buscador() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Buscar aparato...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          setState(() => _filtro = value);
        },
      ),
    );
  }

  Widget _itemAparato(Aparato aparato) {
    return ExpansionTile(
      title: Text(aparato.nombre),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            spacing: 8, // espacio horizontal entre botones
            runSpacing: 8, // espacio vertical si salta de línea
            alignment: WrapAlignment.center,
            children: [
              _botonGrupo('BLANCO', aparato),
              _botonGrupo('NEGRO', aparato),
              _botonGrupo('OTROS', aparato),
            ],
          ),
        ),
      ],
    );
  }

  Widget _botonGrupo(String grupo, Aparato aparato) {
    final estado = aparato.estadoGrupo(grupo);

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8)
        )
      ),
      onPressed: () async {
        final nombreCategoria = await _categoriaService.obtenerNombreCategoria(aparato.categoria);
        final nombreSubcategoria = await _categoriaService.obtenerNombreSubcategoria(aparato.subcategoria);

        if (!context.mounted) return;
          mostrarPopupGrupo(
            context: context,
            estado: estado,
            grupo: grupo,
            categoria: nombreCategoria,
            subcategoria: nombreSubcategoria,
            nombreAparato: aparato.nombre,
          );
      },
      child: Text(grupo),
    );
  }
}