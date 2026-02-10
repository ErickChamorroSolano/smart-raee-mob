import 'package:cloud_firestore/cloud_firestore.dart';

class CategoriaService {
  final _db = FirebaseFirestore.instance;

  Future<String> obtenerNombreCategoria(String codigo) async {
    final query = await _db
        .collection('categoria')
        .where('codigo', isEqualTo: codigo)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return codigo;
    return query.docs.first['nombre'] as String;
  }

  Future<String> obtenerNombreSubcategoria(String codigo) async {
    final query = await _db
        .collection('subcategoria')
        .where('codigo', isEqualTo: codigo)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return codigo;
    return query.docs.first['nombre'] as String;
  }
}