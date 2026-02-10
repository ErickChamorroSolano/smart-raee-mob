import 'package:flutter/material.dart';

void mostrarPopupGrupo({
  required BuildContext context,
  required String estado,
  required String grupo,
  required String categoria,
  required String subcategoria,
}) {
  Color fondo;
  String titulo;
  String detalle;

  switch (estado) {
    case 'LIBRE':
      fondo = Colors.green;
      titulo = 'LIBRE';
      detalle = 'Plástico que está libre de sospecha de tener retardantes de llama bromados COP. su concentración de retardantes de llama bromados COP es inferior a 1000 ppm (GC-MS) o su concentración de bromo es inferior a 658 ppm (XRF). Este plástico puede ser sometido a aprovechamiento.';
      break;
    case 'SOSPECHOSO':
      fondo = Colors.blue;
      titulo = 'SOSPECHOSO';
      detalle =
          'Plástico que está sospechoso de tener retardantes de llama bromados COP. su concentración de bromo es superior a 658 ppm (XRF) y no se ha realizado ensayos de cromatografía. Para este plástico se recomienda realizar prueba de flotación. Si el porcentaje de flotación es mayor al 80% puede ser sometido a aprovechamiento, de lo contrario, se recomienda enviar a eliminación.';
      break;
    case 'CONTAMINADO':
      fondo = Colors.red;
      titulo = 'CONTAMINADO';
      detalle = 'Plástico cuyo contenido de retardantes de llama bromados COP está confirmado. Su concentración de retardantes de llama bromados COP es superior a los 1000ppm (GC-MS). Este plástico debe ser sometido a eliminación.';
      break;
    default:
      fondo = Colors.grey;
      titulo = 'DESCONOCIDO';
      detalle = 'No se pudo determinar el estado del plástico. Se recomienda realizar pruebas adicionales para clasificarlo correctamente.';
  }

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: fondo.withOpacity(0.9),
      title: Text(titulo, style: const TextStyle(color: Colors.white,)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Grupo: $grupo', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            'Categoría: $categoria',
            style: const TextStyle(color: Colors.white),
          ),
          Text(
            'Subcategoría: $subcategoria',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            detalle,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
