import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/listado_muestras.dart';
import 'package:araee/pages/analista/menu_analista.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/utils/error_handler.dart';
import 'package:araee/utils/logger.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ListadoGestoresPage extends StatefulWidget {
  const ListadoGestoresPage({super.key});

  @override
  State<ListadoGestoresPage> createState() => _ListadoGestoresPageState();
}

class _ListadoGestoresPageState extends State<ListadoGestoresPage> {
  Widget _buildGestor(
    BuildContext context,
    Usuario usuario,
    DocumentSnapshot<Object?> gestor,
  ) {
    final gestorData = gestor.data() as Map<String, dynamic>?;

    return Card(
      elevation: 3.0,
      margin: const EdgeInsets.all(6.0),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10.0),
        title: Hero(
          tag: '${gestor.id}Hero',
          child: AutoSizeText(
            gestorData?['razonSocial']?.toString() ?? '',
            softWrap: true,
            textAlign: TextAlign.left,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ),
        isThreeLine: false,
        subtitle: Text(gestorData?['sede']?.toString() ?? ''),
        onTap: () async {
          AppLogger.gestor(
            "Gestor seleccionado: ${gestor.id} - ${gestorData?['razonSocial'] ?? 'Sin nombre'}",
          );
          AppLogger.auth(
            "Usuario que selecciona: ${usuario.safeEmail} (${usuario.id})",
          );

          try {
            // Validar usuario antes de continuar
            if (!usuario.isValid) {
              final errores = usuario.validationErrors.join('\n');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error de validación de usuario:\n$errores'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 5),
                ),
              );
              return;
            }

            // Mostrar indicador de carga
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return const AlertDialog(
                  content: Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 20),
                      Text("Asignando gestor..."),
                    ],
                  ),
                );
              },
            );

            AppLogger.gestor("Iniciando asignación de gestor: ${gestor.id}");

            // 0. Verificar que el gestor existe en Firestore
            AppLogger.debug("Verificando que el gestor existe en Firestore...");
            DocumentSnapshot gestorVerificado = await FirebaseFirestore.instance
                .collection("gestor")
                .doc(gestor.id)
                .get();

            if (!gestorVerificado.exists) {
              throw FirestoreException(
                "El gestor seleccionado no existe en Firestore",
                code: "gestor-not-found",
                originalError: "Selected gestor does not exist in Firestore",
              );
            }
            AppLogger.success("Gestor verificado en Firestore");

            // 0.5. Verificar estado actual del usuario en Firestore
            AppLogger.debug(
              "Verificando estado actual del usuario en Firestore...",
            );
            DocumentSnapshot usuarioActual = await FirebaseFirestore.instance
                .collection("usuario")
                .doc(usuario.id)
                .get();

            if (usuarioActual.exists) {
              final userData = usuarioActual.data() as Map<String, dynamic>?;
              final gestorActual = userData?['gestor']?.toString();
              AppLogger.debug(
                "Gestor actual del usuario en Firestore: '$gestorActual'",
              );
            } else {
              AppLogger.warning(
                "Usuario no encontrado en Firestore, se creará",
              );
            }

            // 1. Actualizar el campo gestor en Firestore
            AppLogger.firebase("Actualizando gestor en Firestore...");
            await FirebaseFirestore.instance
                .collection("usuario")
                .doc(usuario.id)
                .update({'gestor': gestor.id});

            AppLogger.success("Gestor actualizado en Firestore");

            // 1.5. Verificar que se guardó correctamente
            AppLogger.debug(
              "Verificando que el gestor se guardó correctamente...",
            );
            DocumentSnapshot usuarioVerificado = await FirebaseFirestore
                .instance
                .collection("usuario")
                .doc(usuario.id)
                .get();

            if (usuarioVerificado.exists) {
              final userDataVerificado =
                  usuarioVerificado.data() as Map<String, dynamic>?;
              final gestorGuardado = userDataVerificado?['gestor']?.toString();
              AppLogger.debug(
                "Gestor guardado en Firestore: '$gestorGuardado'",
              );

              if (gestorGuardado != gestor.id) {
                throw FirestoreException(
                  "El gestor no se guardó correctamente en Firestore",
                  code: "gestor-save-failed",
                  originalError: "Gestor was not saved correctly in Firestore",
                );
              }
            }
            AppLogger.success("Gestor verificado como guardado correctamente");

            // 2. Actualizar el usuario local en el SecurityBloc
            AppLogger.debug("Actualizando SecurityBloc...");
            final SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(
              context,
            );
            await securityBloc.updateUserGestor(
              gestor as DocumentSnapshot<Map<String, dynamic>>,
            );

            AppLogger.success("Usuario actualizado en SecurityBloc");

            // 3. Actualizar los claims del usuario en Firebase Auth
            AppLogger.auth("Actualizando claims de Firebase Auth...");
            User? currentUser = FirebaseAuth.instance.currentUser;
            if (currentUser != null) {
              // Forzar la actualización del token para que incluya el nuevo gestor
              await currentUser.getIdToken(true);
              AppLogger.success("Token de Firebase Auth actualizado");
            } else {
              AppLogger.warning("No hay usuario de Firebase Auth actual");
            }

            // 4. Cerrar el diálogo de carga
            AppLogger.debug("Cerrando diálogo de carga...");
            Navigator.of(context).pop();

            // 5. Navegar a la pantalla de muestras con reemplazo
            AppLogger.analisis("Navegando a ListadoMuestrasPage...");
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ListadoMuestrasPage(usuario: usuario, gestor: gestor),
              ),
            );

            AppLogger.success("Redirigiendo a ListadoMuestrasPage");

            // 6. Mostrar mensaje de éxito
            ToastWidget.showSuccess(
              context,
              'Gestor ${gestorData?['razonSocial'] ?? 'Sin nombre'} asignado correctamente',
              duration: const Duration(seconds: 2),
            );
          } catch (e) {
            AppLogger.error(
              "Error durante la asignación del gestor: $e",
              error: e,
              stackTrace: StackTrace.current,
            );

            // Cerrar el diálogo de carga
            Navigator.of(context).pop();

            // Obtener mensaje de error apropiado
            final errorMessage = ErrorHandler.getErrorMessage(e);
            final suggestion = ErrorHandler.getRecoverySuggestion(e);
            final isRecoverable = ErrorHandler.isRecoverableError(e);

            // Mostrar mensaje de error mejorado
            ToastWidget.showErrorWithSuggestion(
              context,
              errorMessage,
              suggestion,
              isRecoverable: isRecoverable,
              duration: const Duration(seconds: 8),
            );

            AppLogger.error("Error al asignar gestor: $e");
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: Future.value(FirebaseAuth.instance.currentUser),
      builder: (BuildContext sContext, AsyncSnapshot<User?> uSnapshot) {
        print(
          "👤 FutureBuilder Firebase User - estado: ${uSnapshot.connectionState}",
        );

        if (uSnapshot.hasError) {
          print("❌ Error obteniendo usuario de Firebase: ${uSnapshot.error}");
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text("Error al cargar usuario"),
                ],
              ),
            ),
          );
        }

        if (uSnapshot.connectionState == ConnectionState.waiting) {
          print("⏳ Cargando usuario de Firebase...");
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Cargando información del usuario..."),
                ],
              ),
            ),
          );
        }

        if (uSnapshot.hasData && uSnapshot.data != null) {
          final firebaseUser = uSnapshot.data!;
          AppLogger.auth("Usuario de Firebase obtenido: ${firebaseUser.email}");

          // Crear un usuario temporal para usar en la pantalla
          final usuario = Usuario(
            id: firebaseUser.uid,
            email: firebaseUser.email,
            rol: 'ANALISTA', // Asumimos que es analista porque llegó aquí
            gestor: null,
          );

          // Validar que el usuario temporal es válido
          if (!usuario.isValid) {
            AppLogger.error(
              "Usuario temporal inválido: ${usuario.validationErrors}",
            );
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text("Error: Datos de usuario inválidos"),
                  ],
                ),
              ),
            );
          }

          AppLogger.info("Mostrando pantalla de selección de gestor");
          AppLogger.debug(
            "Usuario: ${usuario.safeEmail}, rol: ${usuario.safeRole}",
          );

          // Verificar si el usuario ya tiene un gestor asignado
          return FutureBuilder<DocumentSnapshot<Object?>>(
            future: FirebaseFirestore.instance
                .collection("usuario")
                .doc(usuario.id)
                .get(),
            builder:
                (
                  BuildContext context,
                  AsyncSnapshot<DocumentSnapshot<Object?>> userSnapshot,
                ) {
                  // Manejar estados de carga y error
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text("Verificando gestor asignado..."),
                          ],
                        ),
                      ),
                    );
                  }

                  if (userSnapshot.hasError) {
                    print(
                      "❌ Error verificando gestor asignado: ${userSnapshot.error}",
                    );
                    // Continuar mostrando la selección de gestor
                  }

                  if (userSnapshot.hasData && userSnapshot.data != null) {
                    final userData =
                        userSnapshot.data!.data() as Map<String, dynamic>?;
                    final gestorId = userData?['gestor']?.toString();

                    print("🔍 Verificando gestor asignado: '$gestorId'");

                    if (gestorId != null && gestorId.isNotEmpty) {
                      print("✅ Usuario ya tiene gestor asignado: $gestorId");

                      // Redirigir automáticamente a la pantalla de análisis
                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                        try {
                          print("🔄 Obteniendo datos del gestor asignado...");
                          DocumentSnapshot gestorDoc = await FirebaseFirestore
                              .instance
                              .collection("gestor")
                              .doc(gestorId)
                              .get();

                          if (gestorDoc.exists) {
                            print(
                              "✅ Gestor encontrado, redirigiendo a muestras...",
                            );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ListadoMuestrasPage(
                                  usuario: usuario,
                                  gestor: gestorDoc,
                                ),
                              ),
                            );
                          } else {
                            print(
                              "⚠️ Gestor asignado no existe, limpiando asignación...",
                            );
                            // Limpiar gestor inválido
                            await FirebaseFirestore.instance
                                .collection("usuario")
                                .doc(usuario.id)
                                .update({'gestor': null});
                          }
                        } catch (e) {
                          print("❌ Error obteniendo gestor asignado: $e");
                        }
                      });

                      // Mostrar pantalla de carga mientras se redirige
                      return const Scaffold(
                        body: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text("Cargando..."),
                              //Text("Redirigiendo a análisis..."),
                            ],
                          ),
                        ),
                      );
                    } else {
                      print(
                        "ℹ️ Usuario no tiene gestor asignado, mostrando selección",
                      );
                    }
                  }

                  // Si no tiene gestor asignado, mostrar la pantalla de selección
                  return Scaffold(
                    appBar: AppBar(
                      title: const Text("Seleccione un gestor"),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.bug_report),
                          onPressed: () async {
                            print("🧪 Prueba de navegación manual");
                            // Crear un gestor de prueba
                            final gestorPrueba = await FirebaseFirestore
                                .instance
                                .collection("gestor")
                                .doc("test")
                                .get();

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ListadoMuestrasPage(
                                  usuario: usuario,
                                  gestor: gestorPrueba,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    drawer: MenuAnalistaPage(usuario: usuario),
                    body: Column(
                      children: [
                        // Header informativo
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          margin: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade700,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Seleccione un Gestor",
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue.shade700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Para continuar, debe seleccionar un gestor de residuos. Esta selección determinará qué análisis podrá visualizar y gestionar.",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.blue.shade600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Lista de gestores
                        Expanded(
                          child: StreamBuilder<QuerySnapshot<Object?>>(
                            stream: FirebaseFirestore.instance
                                .collection("gestor")
                                .snapshots(),
                            builder:
                                (
                                  BuildContext gbContext,
                                  AsyncSnapshot<QuerySnapshot<Object?>>
                                  gSnapshot,
                                ) {
                                  print(
                                    "🔍 Estado de gestores: ${gSnapshot.connectionState}",
                                  );
                                  if (gSnapshot.hasError) {
                                    print("❌ Error: ${gSnapshot.error}");
                                    return Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.wifi_off,
                                            size: 64,
                                            color: Colors.orange[300],
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            "Error de conectividad",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            "No se pudo conectar con la base de datos.\nVerifique su conexión a internet.",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Colors.grey[600],
                                                ),
                                            textAlign: TextAlign.center,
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
                                  if (gSnapshot.hasData) {
                                    print(
                                      "📦 Gestores recibidos: ${gSnapshot.data!.docs.length}",
                                    );
                                  }
                                  if (gSnapshot.hasData &&
                                      gSnapshot.data != null) {
                                    if (gSnapshot.data!.docs.isEmpty) {
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.business_outlined,
                                              size: 64,
                                              color: Colors.grey[400],
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              "No hay gestores disponibles",
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              "No se encontraron gestores registrados en el sistema",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.grey[600],
                                                  ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    return GridView.extent(
                                      shrinkWrap: true,
                                      maxCrossAxisExtent: 600,
                                      childAspectRatio: 4,
                                      children: gSnapshot.data!.docs
                                          .map(
                                            (
                                              DocumentSnapshot<Object?>
                                              documentSnapshot,
                                            ) => _buildGestor(
                                              gbContext,
                                              usuario,
                                              documentSnapshot,
                                            ),
                                          )
                                          .toList(),
                                    );
                                  }
                                  return Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SpinKitThreeBounce(
                                          color: Theme.of(context).primaryColor,
                                          size: 30,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          "Cargando gestores...",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: Colors.grey[600],
                                              ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                          ),
                        ),
                      ],
                    ),
                  );
                },
          );
        }

        print("🟡 No hay usuario de Firebase autenticado");
        // Si no hay usuario de Firebase, redirigir al login
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        });
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Redirigiendo al login..."),
              ],
            ),
          ),
        );
      },
    );
  }
}
