import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/listado_aparatos.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'editar_muestra_analista.dart';
import 'listado_gestores.dart';
import 'package:araee/widget/ToastWidget.dart';

class ListadoMuestrasPage extends StatefulWidget {
  final Usuario usuario;
  final DocumentSnapshot<Object?> gestor;
  final DateTime? fechaSeleccionada;
  final int? selectedIndex;

  const ListadoMuestrasPage({
    super.key,
    required this.usuario,
    required this.gestor,
    this.fechaSeleccionada,
    this.selectedIndex,
  });

  @override
  State<ListadoMuestrasPage> createState() => _ListadoMuestrasPageState();
}

class _ListadoMuestrasPageState extends State<ListadoMuestrasPage> {
  SharedPreferences? _sharedPreferences;
  int _bottomSelectedIndex = -1;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    if (widget.selectedIndex != null) {
      _bottomSelectedIndex = widget.selectedIndex!;
    } else {
      // Inicializar con 0 por defecto para mostrar análisis inmediatamente
      _bottomSelectedIndex = 0;

      SharedPreferences.getInstance().then((
        SharedPreferences sharedPreferences,
      ) {
        _sharedPreferences = sharedPreferences;
        if (_sharedPreferences!.containsKey("lmBottomSelectedIndex")) {
          setState(() {
            _bottomSelectedIndex =
                _sharedPreferences!.getInt("lmBottomSelectedIndex") ?? 0;
            print("lmBottomSelectedIndex :: get :: $_bottomSelectedIndex");
          });
        }
      });
    }

    // Sincronizar contadores de fracciones para todas las muestras del gestor
    print('🔧 DEBUG: Iniciando sincronización de contadores en initState');
    _sincronizarContadoresFracciones();

    super.initState();
  }

  @override
  void dispose() {
    if (_sharedPreferences != null) {
      _sharedPreferences!
          .setInt("lmBottomSelectedIndex", _bottomSelectedIndex)
          .then((bool result) {
            print("lmBottomSelectedIndex :: set :: \\$_bottomSelectedIndex");
          });
    }
    super.dispose();
  }

  Color _getColor(String? grupo) {
    switch (grupo) {
      case 'LIBRE':
        return Colors.green;
      case 'SOSPECHOSO':
        return Colors.blue;
      case 'CONTAMINADO':
        return Colors.red;
      default:
        return Colors.white;
    }
  }

  bool _isFracciones(num? version, String? grupo) {
    switch (grupo) {
      case 'LIBRE':
        return version != null && version == 3;
      case 'SOSPECHOSO':
        return true;
      case 'CONTAMINADO':
        return false;
      default:
        return false;
    }
  }

  /// Sincroniza los contadores de fracciones para todas las muestras del gestor
  Future<void> _sincronizarContadoresFracciones() async {
    try {
      print(
        '🔧 DEBUG: Sincronizando contadores de fracciones para gestor: ${widget.gestor.id}',
      );

      // Obtener todas las muestras del gestor
      QuerySnapshot muestrasSnapshot = await FirebaseFirestore.instance
          .collection("analisis")
          .where("gestor", isEqualTo: widget.gestor.id)
          .get();

      print(
        '🔧 DEBUG: Total de muestras encontradas: ${muestrasSnapshot.docs.length}',
      );

      int muestrasCorregidas = 0;

      for (var muestraDoc in muestrasSnapshot.docs) {
        try {
          final muestraData = muestraDoc.data() as Map<String, dynamic>?;
          final muestraId = muestraData?['id'] ?? muestraDoc.id;

          print('🔧 DEBUG: Procesando muestra: $muestraId');

          // Obtener fracciones reales de la subcolección
          QuerySnapshot fraccionesSnapshot = await muestraDoc.reference
              .collection("fraccion")
              .get();

          int fraccionesReales = fraccionesSnapshot.docs.length;
          print('🔧 DEBUG: Fracciones reales encontradas: $fraccionesReales');

          // Obtener contador actual
          final fraccionData =
              muestraData?['fraccion'] as Map<String, dynamic>?;
          int contadorActual = fraccionData?['total'] ?? 0;
          print('🔧 DEBUG: Contador actual: $contadorActual');

          // Si hay inconsistencia, corregir
          if (contadorActual != fraccionesReales) {
            print(
              '⚠️ DEBUG: Inconsistencia detectada! Contador: $contadorActual, Reales: $fraccionesReales',
            );

            // Actualizar el contador en Firestore
            await muestraDoc.reference.update({
              'fraccion.total': fraccionesReales,
            });

            muestrasCorregidas++;
            print(
              '✅ DEBUG: Contador corregido para muestra $muestraId: $contadorActual → $fraccionesReales',
            );
          } else {
            print('✅ DEBUG: Contador correcto para muestra $muestraId');
          }
        } catch (e) {
          print('❌ ERROR corrigiendo muestra ${muestraDoc.id}: $e');
        }
      }

      if (muestrasCorregidas > 0) {
        print('✅ DEBUG: Total de muestras corregidas: $muestrasCorregidas');
        if (mounted) {
          ToastWidget.showSuccess(
            context,
            'Contadores de fracciones corregidos automáticamente',
            duration: const Duration(seconds: 2),
          );
        }
      } else {
        print('✅ DEBUG: Todos los contadores están sincronizados');
      }
    } catch (e) {
      print('❌ ERROR al sincronizar contadores: $e');
    }
  }

  Widget _buildMuestra(
    BuildContext context,
    DocumentSnapshot<Object?> muestra,
  ) {
    final muestraData = muestra.data() as Map<String, dynamic>?;
    Timestamp? fsT = muestraData?['fechaHora'];
    String fechaHora = fsT != null
        ? DateFormat("yyyy/MM/dd HH:mm:ss").format(fsT.toDate())
        : '';
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: FutureBuilder<DocumentSnapshot<Object?>>(
        future: FirebaseFirestore.instance
            .collection("aparato")
            .doc(muestraData?['aparato'])
            .get(),
        builder:
            (
              BuildContext aContext,
              AsyncSnapshot<DocumentSnapshot<Object?>> aSnapshot,
            ) {
              final aparatoData =
                  aSnapshot.data?.data() as Map<String, dynamic>?;
              final grupo = aparatoData?['grupos']?[muestraData?['color']]
                  ?.toString();
              return GestureDetector(
                onTap: () async {
                  String? message = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditarMuestraAnalistaPage(
                        usuario: widget.usuario,
                        aparato: aSnapshot.data!,
                        muestra: muestra,
                      ),
                    ),
                  );
                  if (message != null) {
                    ToastWidget.showSuccess(
                      context,
                      message,
                      duration: const Duration(seconds: 3),
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(
                    16.0,
                  ), // Aumentado para dar más espacio al contenido
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${muestraData?['id'] ?? '...'}',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              aSnapshot.hasData && aparatoData != null
                                  ? "${aparatoData['nombre']}"
                                  : "...",
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Fecha y hora: $fechaHora",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Contenedor principal para el botón y el indicador
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Botón azul con indicador superpuesto
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 65,
                                height: 45,
                                decoration: BoxDecoration(
                                  color: _getColor(grupo),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getColor(grupo).withOpacity(0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    _isFracciones(
                                          muestraData?['version'],
                                          grupo,
                                        )
                                        ? 'fracciones'
                                        : 'ppr Br',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          fontSize: 9,
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ),
                              // Indicador de conteo en la esquina superior derecha
                              if (_isFracciones(
                                    muestraData?['version'],
                                    grupo,
                                  ) &&
                                  (muestraData?['fraccion']
                                          as Map<String, dynamic>?)?['total'] !=
                                      null)
                                Positioned(
                                  top: -3,
                                  right: -3,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.withOpacity(0.4),
                                          blurRadius: 3,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),
                                    child: Text(
                                      (muestraData?['fraccion']
                                                  as Map<
                                                    String,
                                                    dynamic
                                                  >?)?['total']
                                              ?.toString() ??
                                          '0',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
      ),
    );
  }

  Color _getDecorationColor(int estado) {
    switch (estado) {
      case 0:
        return Colors.redAccent;
      case 1:
        return Colors.deepOrangeAccent;
      case 2:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoText(int estado) {
    switch (estado) {
      case 0:
        return "Vacías";
      case 1:
        return "Sin analisis";
      case 2:
        return "Completas";
      default:
        return "Desconocido";
    }
  }

  Future<void> _verificarAnalisisDisponibles() async {
    try {
      print(
        "🔍 Verificando análisis disponibles para gestor: ${widget.gestor.id}",
      );

      // Consultar todos los análisis del gestor sin filtro de estado
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("analisis")
          .where("gestor", isEqualTo: widget.gestor.id)
          .limit(5)
          .get();

      print(
        "📊 Total de análisis encontrados para el gestor: ${snapshot.docs.length}",
      );

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        print("   - Análisis: ${data?['id']} (Estado: ${data?['estado']})");
      }

      // Verificar análisis por estado
      for (int estado = 0; estado <= 2; estado++) {
        QuerySnapshot estadoSnapshot = await FirebaseFirestore.instance
            .collection("analisis")
            .where("gestor", isEqualTo: widget.gestor.id)
            .where("estado", isEqualTo: estado)
            .limit(1)
            .get();

        print(
          "   Estado $estado (${_getEstadoText(estado)}): ${estadoSnapshot.docs.length} análisis",
        );
      }
    } catch (e) {
      print("❌ Error verificando análisis disponibles: $e");
    }
  }

  Future<void> _ejecutarPruebaCompleta() async {
    try {
      print("🧪 Iniciando prueba completa de consulta...");

      // Obtener usuario actual
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        print("❌ No hay usuario autenticado");
        return;
      }

      print("✅ Usuario autenticado: ${currentUser.email}");

      // Obtener el gestor del usuario desde Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("usuario")
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        print("❌ Usuario no encontrado en Firestore");
        return;
      }

      final userData = userDoc.data() as Map<String, dynamic>?;
      final gestorId = userData?['gestor']?.toString();

      print("✅ Gestor en Firestore: $gestorId");
      print("✅ Gestor en widget: ${widget.gestor.id}");

      // Verificar que coincidan
      if (gestorId != widget.gestor.id) {
        print("⚠️ ADVERTENCIA: Los gestores no coinciden!");
        print("   Firestore: $gestorId");
        print("   Widget: ${widget.gestor.id}");
      }

      // Consultar todos los análisis del gestor
      QuerySnapshot allAnalisisSnapshot = await FirebaseFirestore.instance
          .collection("analisis")
          .where("gestor", isEqualTo: widget.gestor.id)
          .limit(20)
          .get();

      print(
        "📊 Total de análisis del gestor: ${allAnalisisSnapshot.docs.length}",
      );

      // Agrupar por estado
      Map<int, int> analisisPorEstado = {};
      for (var doc in allAnalisisSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        final estado = data?['estado'] as int? ?? -1;
        analisisPorEstado[estado] = (analisisPorEstado[estado] ?? 0) + 1;
      }

      print("📊 Distribución por estado:");
      analisisPorEstado.forEach((estado, cantidad) {
        print(
          "   Estado $estado (${_getEstadoText(estado)}): $cantidad análisis",
        );
      });

      // Verificar la consulta específica que se está usando
      Query<Object?> query = FirebaseFirestore.instance
          .collection("analisis")
          .where("gestor", isEqualTo: widget.gestor.id)
          .where("estado", isEqualTo: _bottomSelectedIndex);

      QuerySnapshot querySnapshot = await query.limit(5).get();
      print(
        "📊 Consulta actual (estado $_bottomSelectedIndex): ${querySnapshot.docs.length} análisis",
      );
    } catch (e) {
      print("❌ Error durante la prueba completa: $e");
    }
  }

  List<Widget> groupByDate(List<DocumentSnapshot<Object?>> muestras) {
    Map<String, num> mapCount = {};
    for (var muestra in muestras) {
      final muestraData = muestra.data() as Map<String, dynamic>?;
      Timestamp? fechaHora = muestraData?['fechaHora'];
      String key = fechaHora != null
          ? DateFormat("yyyy/MM/dd").format(fechaHora.toDate())
          : '';
      num qt = mapCount.containsKey(key) ? mapCount[key]! : 0;
      mapCount[key] = qt + 1;
    }
    List<Widget> retValue = [];
    mapCount.forEach((String key, num qt) {
      retValue.add(
        Card(
          elevation: 2,
          child: ListTile(
            title: Text(key, style: Theme.of(context).textTheme.titleLarge),
            trailing: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getDecorationColor(_bottomSelectedIndex),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  "$qt",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListadoMuestrasPage(
                    usuario: widget.usuario,
                    gestor: widget.gestor,
                    fechaSeleccionada: DateFormat(
                      "yyyy/MM/dd HH:mm:ss",
                    ).parse("$key 00:00:00"),
                    selectedIndex: _bottomSelectedIndex,
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
    return retValue;
  }

  @override
  Widget build(BuildContext context) {
    // Validación: Verificar que el gestor sea válido
    if (!widget.gestor.exists) {
      // Si no hay gestor válido, redirigir a selección de gestor
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const ListadoGestoresPage()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debe seleccionar un gestor para continuar'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      });
      // Retornar una pantalla de carga mientras se redirige
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final gestorData = widget.gestor.data() as Map<String, dynamic>?;
    final gestorNombre = gestorData?['razonSocial']?.toString() ?? 'Gestor';
    final gestorSede = gestorData?['sede']?.toString() ?? '';

    print(
      "🔍 Construyendo consulta para gestor: ${widget.gestor.id} ($gestorNombre)",
    );

    Query<Object?> query = FirebaseFirestore.instance
        .collection("analisis")
        .where("gestor", isEqualTo: widget.gestor.id)
        .where("estado", isEqualTo: _bottomSelectedIndex);

    if (widget.fechaSeleccionada == null) {
      query = query.orderBy("fechaHora", descending: true);
    } else {
      query = query.where(
        "fechaHora",
        isGreaterThanOrEqualTo: widget.fechaSeleccionada,
      );
      query = query.where(
        "fechaHora",
        isLessThan: widget.fechaSeleccionada!.add(const Duration(days: 1)),
      );
      query = query.orderBy("fechaHora", descending: true);
    }

    print(
      "📊 Consulta configurada: gestor=${widget.gestor.id}, estado=$_bottomSelectedIndex",
    );
    print("🔍 Query completa: ${query.toString()}");

    // Verificar análisis disponibles para debug
    _verificarAnalisisDisponibles();

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          widget.fechaSeleccionada != null
              ? "Muestras \\${DateFormat("yyyy/MM/dd").format(widget.fechaSeleccionada!)}"
              : "Muestras",
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Cambiar gestor',
            onPressed: () async {
              // Eliminar el gestor asignado en Firestore para este usuario
              await FirebaseFirestore.instance
                  .collection("usuario")
                  .doc(widget.usuario.id)
                  .update({'gestor': null});
              if (context.mounted) {
                // Redirigir a la pantalla de selección de gestor
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const ListadoGestoresPage(),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              await _verificarAnalisisDisponibles();
              ToastWidget.showInfo(
                context,
                'Información de debug enviada a la consola',
                duration: const Duration(seconds: 2),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: () async {
              await _ejecutarPruebaCompleta();
              ToastWidget.showInfo(
                context,
                'Prueba completa ejecutada - revisa la consola',
                duration: const Duration(seconds: 3),
              );
            },
          ),
          IconButton(
            icon: const Icon(FontAwesomeIcons.plus),
            onPressed: () async {
              String? message = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListadoAparatosPage(
                    usuario: widget.usuario,
                    gestor: widget.gestor,
                  ),
                ),
              );
              if (message != null) {
                ToastWidget.showSuccess(
                  context,
                  message,
                  duration: const Duration(seconds: 3),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        shrinkWrap: true,
        children: <Widget>[
          // Header con información del gestor
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 12.0,
              horizontal: 16.0,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
                width: 1,
              ),
            ),
            margin: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.business,
                        color: Theme.of(context).primaryColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Gestor Asignado",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Hero(
                  tag: '${widget.gestor.id}Hero',
                  child: AutoSizeText(
                    gestorNombre,
                    softWrap: true,
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
                if (gestorSede.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 3),
                      Text(
                        gestorSede,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
          // Lista de análisis
          _bottomSelectedIndex >= 0
              ? StreamBuilder<QuerySnapshot<Object?>>(
                  stream: query.snapshots(),
                  builder:
                      (
                        BuildContext abContext,
                        AsyncSnapshot<QuerySnapshot<Object?>> aSnapshot,
                      ) {
                        if (aSnapshot.hasError) {
                          print(
                            "❌ Error en consulta de análisis: ${aSnapshot.error}",
                          );
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.red[300],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "Error al cargar análisis",
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Gestor: ${widget.gestor.id}\nEstado: $_bottomSelectedIndex",
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.grey[600]),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Verifique su conexión e intente nuevamente",
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      // Forzar rebuild
                                    });
                                  },
                                  child: const Text("Reintentar"),
                                ),
                              ],
                            ),
                          );
                        }

                        if (aSnapshot.hasData && aSnapshot.data != null) {
                          final analisis = aSnapshot.data!.docs;
                          print(
                            "📊 Análisis cargados: ${analisis.length} para gestor ${widget.gestor.id}",
                          );

                          if (analisis.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "No hay análisis disponibles",
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Gestor: $gestorNombre\nEstado: ${_getEstadoText(_bottomSelectedIndex)}",
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: Colors.grey[600]),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "No se encontraron análisis para este gestor en el estado seleccionado",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[600]),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }

                          List<Widget> childrens;
                          if (widget.fechaSeleccionada == null) {
                            childrens = groupByDate(analisis);
                          } else {
                            childrens = analisis
                                .map(
                                  (DocumentSnapshot<Object?> analisis) =>
                                      _buildMuestra(abContext, analisis),
                                )
                                .toList();
                          }
                          return RefreshIndicator(
                            onRefresh: () async {
                              print('🔄 DEBUG: Pull-to-refresh iniciado');
                              // Forzar sincronización de contadores
                              await _sincronizarContadoresFracciones();
                              // Esperar un momento para que se actualice la UI
                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );
                              print('✅ DEBUG: Pull-to-refresh completado');
                            },
                            child: ListView(
                              shrinkWrap: true,
                              physics: const ScrollPhysics(),
                              children: childrens,
                            ),
                          );
                        }
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SpinKitThreeBounce(
                                color: Theme.of(context).primaryColor,
                                size: 30,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Cargando análisis...",
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        );
                      },
                )
              : Center(
                  child: SpinKitThreeBounce(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
        ],
      ),
      bottomNavigationBar: _bottomSelectedIndex >= 0
          ? BottomNavigationBar(
              currentIndex: _bottomSelectedIndex,
              selectedFontSize: 14.0,
              unselectedFontSize: 10.0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(FontAwesomeIcons.clipboard),
                  label: "Vacías",
                ),
                BottomNavigationBarItem(
                  icon: Icon(FontAwesomeIcons.solidClipboard),
                  label: "Sin analisis",
                ),
                BottomNavigationBarItem(
                  icon: Icon(FontAwesomeIcons.clipboardCheck),
                  label: "Completas",
                ),
              ],
              onTap: (int bottomSelectedIndex) {
                setState(() {
                  _bottomSelectedIndex = bottomSelectedIndex;
                });
              },
            )
          : null,
    );
  }
}
