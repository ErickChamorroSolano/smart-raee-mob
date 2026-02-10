import 'dart:async';
import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/bloc/VersionBloc.dart';
import 'package:araee/pages/home/home.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:araee/utils/error_handler.dart';
import 'package:araee/utils/logger.dart';
import 'package:araee/utils/validators.dart';
import 'package:araee/widget/ToastWidget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:araee/pages/operador/listado_aparatos.dart';
import 'package:araee/pages/analista/listado_gestores.dart';
import 'package:araee/pages/otro/no_disponible.dart';

import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? username;
  String? password;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Método para manejar el pegado de texto
  void _handlePaste(BuildContext context, TextEditingController controller) {
    // Mostrar un mensaje informativo
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Use Ctrl+V para pegar texto'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _performLogin() async {
    if (_formKey.currentState?.validate() != true) {
      AppLogger.debug('❌ Formulario no válido (validate=false)');
      return;
    }

    // PRIMERO guarda los valores del formulario
    _formKey.currentState?.save();

    // Validación adicional antes del login
    final emailError = Validators.email(username, fieldName: 'Usuario');
    final passwordError = Validators.minLength(
      password,
      6,
      fieldName: 'Contraseña',
    );

    AppLogger.debug('📝 username: "${username ?? "null"}"');
    AppLogger.debug('📝 password: "${password ?? "null"}"');
    AppLogger.debug('🟠 emailError: ${emailError ?? 'null'}');
    AppLogger.debug('🟠 passwordError: ${passwordError ?? 'null'}');

    if (emailError != null || passwordError != null) {
      ToastWidget.showError(
        context,
        'Por favor corrija los errores en el formulario',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);

      // Intentar login con timeout
      final usuario = await securityBloc
          .login(username ?? '', password ?? '')
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Tiempo de espera agotado',
                const Duration(seconds: 30),
              );
            },
          );

      if (usuario != null) {
        AppLogger.success(
          "Login exitoso para usuario: ${usuario.email} con rol: ${usuario.rol}",
        );

        // Mostrar mensaje de éxito
        if (mounted) {
          ToastWidget.showSuccess(context, "Login exitoso. Redirigiendo...");

          // Forzar navegación después del login exitoso
          AppLogger.auth("Forzando navegación después del login exitoso");

          // Esperar un momento para que el toast se muestre
          await Future.delayed(const Duration(milliseconds: 500));

          // Navegar según el rol del usuario
          if (mounted) {
            switch (usuario.rol) {
              case 'OPERADOR':
                AppLogger.operacion("Navegando OPERADOR a ListadoAparatosPage");
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => ListadoAparatosPage(),
                  ),
                );
                break;
              case 'ANALISTA':
                AppLogger.analisis("Navegando ANALISTA a ListadoGestoresPage");
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const ListadoGestoresPage(),
                  ),
                );
                break;
              default:
                AppLogger.warning("Rol no reconocido: ${usuario.rol}");
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const NoDisponiblePage(),
                  ),
                );
                break;
            }
          }
        }
      } else {
        throw Exception('Credenciales inválidas');
      }
    } on FirebaseAuthException catch (e) {
      final errorMessage = ErrorHandler.handleAuthError(e);
      final isRecoverable = ErrorHandler.isRecoverableError(e);
      final suggestion = ErrorHandler.getRecoverySuggestion(e);

      if (mounted) {
        ToastWidget.showErrorWithSuggestion(context, errorMessage, suggestion);
      }
    } on TimeoutException catch (e) {
      final errorMessage = ErrorHandler.handleNetworkError(e);
      final suggestion = ErrorHandler.getRecoverySuggestion(e);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                Text(
                  suggestion,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade100,
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } on AppException catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      final suggestion = ErrorHandler.getRecoverySuggestion(e);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                Text(
                  suggestion,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
            backgroundColor: Colors.red.shade100,
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } catch (e) {
      AppLogger.error("Error inesperado en login: $e");
      final errorMessage = ErrorHandler.getErrorMessage(e);
      final suggestion = ErrorHandler.getRecoverySuggestion(e);

      if (mounted) {
        ToastWidget.showErrorWithSuggestion(context, errorMessage, suggestion);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    VersionBloc versionBloc = AppBlocProvider.versionBlocOf(context);

    return Scaffold(
      // Fondo degradado
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFe0e7ff), Color(0xFFf8fafc)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 36,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Logo personalizado
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.1),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/icons/icon512.png',
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        "Smart RAEE",
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Ingreso",
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 24),
                      // Usuario
                      TextFormField(
                        controller: _usernameController,
                        validator: (value) =>
                            Validators.email(value, fieldName: 'Usuario'),
                        onSaved: (value) {
                          username = value;
                        },
                        autofocus: true,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          labelText: 'Usuario',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      // Contraseña
                      TextFormField(
                        controller: _passwordController,
                        validator: (value) => Validators.minLength(
                          value,
                          6,
                          fieldName: 'Contraseña',
                        ),
                        onSaved: (value) {
                          password = value;
                        },
                        keyboardType: TextInputType.text,
                        obscureText: true,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _performLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  "Ingresar",
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(color: Colors.white),
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomePage()),
                              (route) => false);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF067a82),
                            ),
                            child: Text(
                              'Volver',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 18),
                      FutureBuilder<String>(
                        future: versionBloc.getCurrentVersion(),
                        builder:
                            (
                              BuildContext cvContext,
                              AsyncSnapshot<String> cvSnapshot,
                            ) {
                              if (cvSnapshot.hasData &&
                                  cvSnapshot.data != null) {
                                return Text(
                                  "Versión: ${cvSnapshot.data}",
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.grey),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
