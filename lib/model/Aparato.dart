import 'package:cloud_firestore/cloud_firestore.dart';

class Aparato {
  final String id;
  final String codigo;
  final String nombre;
  final String categoria;
  final String subcategoria;

  final Map<String, dynamic> grupos;
  final Map<String, dynamic> incertidumbre;
  final Map<String, dynamic> nroEquipos;
  final Map<String, dynamic> nroEquiposCont;
  final Map<String, dynamic> ppmBr;

  final String pPlastico;
  final String pTotal;

  Aparato({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.subcategoria,
    required this.grupos,
    required this.incertidumbre,
    required this.nroEquipos,
    required this.nroEquiposCont,
    required this.ppmBr,
    required this.pPlastico,
    required this.pTotal,
  });

  factory Aparato.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    Map<String, dynamic> _map(dynamic value) {
      if (value == null) return {};
      return Map<String, dynamic>.from(value);
    }

    return Aparato(
      id: data['id'] ?? doc.id,
      codigo: data['codigo'] ?? '',
      nombre: data['nombre'] ?? '',
      categoria: data['categoria'] ?? '',
      subcategoria: data['subcategoria'] ?? '',

      grupos: _map(data['grupos']),
      incertidumbre: _map(data['incertidumbre']),
      nroEquipos: _map(data['nroEquipos']),
      nroEquiposCont: _map(data['nroEquiposCont']),
      ppmBr: _map(data['ppmBr']),

      pPlastico: data['pPlastico']?.toString() ?? '',
      pTotal: data['pTotal']?.toString() ?? '',
    );
  }

  /// Acceso seguro al estado del grupo (BLANCO / NEGRO / OTROS)
  String estadoGrupo(String grupo) {
    return grupos[grupo] ?? 'DESCONOCIDO';
  }
}