import 'package:flutter/material.dart';

void mostrarPopupGrupo({
  required BuildContext context,
  required String estado,
  required String grupo,
  required String categoria,
  required String subcategoria,
  required String nombreAparato,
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
      //title: Text(nombreAparato, style: const TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 🔹 Nombre del aparato
          Text(
            nombreAparato,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16, // mediano
              fontWeight: FontWeight.w500,
              color: Colors.white
            ),
          ),

          const SizedBox(height: 8),

          // 🔹 Estado
          Text(
            estado,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: estado == 'CONTAMINADO' ? 35 : 40, // más pequeño si es CONTAMINADO
              fontWeight: FontWeight.bold,
              color: Colors.white
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Grupo
          _filaEtiqueta(
            etiqueta: 'Grupo:',
            valor: grupo,
          ),

          const SizedBox(height: 6),

          // 🔹 Categoría
          _filaEtiqueta(
            etiqueta: 'Categoría:',
            valor: categoria,
          ),

          const SizedBox(height: 6),

          // 🔹 Subcategoría
          _filaEtiqueta(
            etiqueta: 'Subcategoría:',
            valor: subcategoria,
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

Widget _filaEtiqueta({
  required String etiqueta,
  required String valor,
}) {
  return RichText(
    textAlign: TextAlign.left,
    text: TextSpan(
      style: const TextStyle(
        fontSize: 14,
        color: Colors.white,
      ),
      children: [
        TextSpan(
          text: '$etiqueta ',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        TextSpan(
          text: valor,
          style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white),
        ),
      ],
    ),
  );
}