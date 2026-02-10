import 'dart:async';
import 'package:araee/pages/analista/listado_gestores.dart';
import 'package:araee/pages/home/home.dart';
import 'package:araee/pages/operador/listado_aparatos.dart';
import 'package:araee/pages/otro/no_disponible.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/utils/logger.dart';
import 'package:araee/widget/WaitingWidget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:oktoast/oktoast.dart';
//import 'package:araee/pages/login.dart';

/// Token de Firebase Cloud Messaging para notificaciones push
String? fcmKey;

/// Punto de entrada principal de la aplicación Smart RAEE
///
/// Este método inicializa Firebase y ejecuta la aplicación Flutter.
/// Se ejecuta antes de que se construya cualquier widget.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar manejo de errores para evitar crashes del framework
  FlutterError.onError = (FlutterErrorDetails details) {
    // Log del error pero no crashear la app
    print('🚨 FLUTTER ERROR: ${details.exception}');
    print('📍 Stack trace: ${details.stack}');
  };

  AppLogger.firebase("Inicializando Firebase...");
  await Firebase.initializeApp();
  AppLogger.success("Firebase inicializado correctamente");
  runApp(AppBlocProvider(child: MyApp()));
}

/// Paleta de colores de la aplicación Smart RAEE
///
/// Colores principales utilizados en toda la aplicación:
/// - Verde oscuro: 0xFF296f37
/// - Verde claro: 0xFF8FC73E
/// - Azul: 0xFF3C8291, 0xFF067a82
/// - Teal: 0xFF067a82 (color primario)
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

/// Estado principal de la aplicación que maneja la autenticación y navegación
class _MyAppState extends State<MyApp> {
  /// Página mostrada cuando el usuario no tiene permisos para acceder
  final noDisponiblePage = NoDisponiblePage();

  @override
  void initState() {
    super.initState();
    _initializeFirebaseMessaging();
  }

  /// Inicializa Firebase Cloud Messaging para notificaciones push
  Future<void> _initializeFirebaseMessaging() async {
    try {
      AppLogger.firebase("Configurando Firebase Cloud Messaging...");

      // Solicitar permisos para notificaciones
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      AppLogger.firebase("Estado de permisos: ${settings.authorizationStatus}");

      // Configurar manejo de mensajes en primer plano
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        AppLogger.firebase(
          "Mensaje recibido en primer plano: ${message.messageId}",
        );
        // Aquí se puede implementar la lógica para mostrar notificaciones locales
      });

      // Configurar manejo de mensajes cuando la app está en background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        AppLogger.firebase(
          "App abierta desde notificación: ${message.messageId}",
        );
        // Aquí se puede implementar la navegación basada en la notificación
      });

      // Obtener token FCM
      fcmKey = await messaging.getToken();
      AppLogger.firebase("Token FCM obtenido: ${fcmKey?.substring(0, 20)}...");
    } catch (e) {
      AppLogger.error("Error configurando Firebase Messaging: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return OKToast(
      child: MaterialApp(
        title: 'Smart RAEE',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          primaryColor: const Color(0xFF067a82),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (BuildContext uContext, AsyncSnapshot<User?> uSnapshot) {
            AppLogger.auth(
              "Estado de autenticación: ${uSnapshot.connectionState}",
            );
            AppLogger.auth(
              "Datos de usuario: ${uSnapshot.data?.email ?? 'null'}",
            );
            AppLogger.auth("ConnectionState: ${uSnapshot.connectionState}");

            if (uSnapshot.hasError) {
              AppLogger.error("Error en autenticación: ${uSnapshot.error}");
            }

            if (uSnapshot.connectionState == ConnectionState.waiting) {
              AppLogger.auth("Esperando datos de autenticación...");
              return const WaitingWidget(message: "Conectando...");
            }

            if (uSnapshot.hasData && uSnapshot.data != null) {
              AppLogger.auth("Usuario autenticado: ${uSnapshot.data!.email}");
              AppLogger.auth("UID del usuario: ${uSnapshot.data!.uid}");

              // Verificar claims del usuario para determinar el rol
              return FutureBuilder<IdTokenResult>(
                future: uSnapshot.data!.getIdTokenResult(),
                builder:
                    (
                      BuildContext u2Context,
                      AsyncSnapshot<IdTokenResult> u2Snapshot,
                    ) {
                      if (u2Snapshot.hasError) {
                        AppLogger.error(
                          "Error obteniendo claims: ${u2Snapshot.error}",
                        );
                        return noDisponiblePage;
                      }

                      if (u2Snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const WaitingWidget(
                          message: "Verificando permisos...",
                        );
                      }

                      if (u2Snapshot.hasData && u2Snapshot.data != null) {
                        try {
                          // Verificar versión de la aplicación si es necesario
                          AppLogger.debug(
                            "Claims del usuario: ${u2Snapshot.data!.claims}",
                          );
                          AppLogger.debug(
                            "Rol del usuario: ${u2Snapshot.data!.claims?['rol']}",
                          );
                        } catch (error) {
                          AppLogger.error(
                            "Error en verificación de versión: $error",
                          );
                        }

                        // Navegar según el rol del usuario
                        switch (u2Snapshot.data!.claims?['rol']) {
                          case 'OPERADOR':
                            {
                              AppLogger.operacion(
                                "Redirigiendo OPERADOR a ListadoAparatosPage",
                              );
                              return ListadoAparatosPage();
                            }
                          case 'ANALISTA':
                            {
                              AppLogger.analisis(
                                "Analista detectado, redirigiendo a selección de gestor",
                              );
                              AppLogger.debug(
                                "Claims completos: ${u2Snapshot.data!.claims}",
                              );
                              AppLogger.debug(
                                "UID del usuario: ${uSnapshot.data!.uid}",
                              );
                              return const ListadoGestoresPage();
                            }
                          default:
                            {
                              AppLogger.warning(
                                "Rol no reconocido: ${u2Snapshot.data!.claims?['rol']}, redirigiendo a NoDisponiblePage",
                              );
                              return noDisponiblePage;
                            }
                        }
                      }

                      AppLogger.info("Mostrando pantalla de carga...");
                      AppLogger.debug(
                        "No hay datos en FutureBuilder de claims",
                      );
                      return const WaitingWidget(
                        message: "Cargando perfil de usuario",
                      );
                    },
              );
            }

            // Usuario no autenticado, mostrar pantalla de login
            AppLogger.auth("Usuario no autenticado, mostrando home");
            AppLogger.auth(
              "ConnectionState final: ${uSnapshot.connectionState}",
            );
            AppLogger.auth("HasData: ${uSnapshot.hasData}");
            AppLogger.auth("Data: ${uSnapshot.data?.email ?? 'null'}");
            // return const LoginPage();
            return const HomePage();
          },
        ),
      ),
    );
  }
}
