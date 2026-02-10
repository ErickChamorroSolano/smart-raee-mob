import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/analista/listado_solicitudes.dart';
import 'package:araee/pages/home/home.dart';
// import 'package:araee/pages/login.dart';
import 'package:araee/pages/password.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MenuAnalistaPage extends StatelessWidget {
  final Usuario usuario;

  const MenuAnalistaPage({super.key, required this.usuario});

  /// Muestra el diálogo de licencias en español
  void _showLicensesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Licencias de Software'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Esta aplicación utiliza las siguientes librerías de código abierto:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text('• Flutter - Framework de desarrollo'),
                Text('• Firebase - Servicios en la nube'),
                Text('• Font Awesome - Iconos'),
                Text('• Package Info Plus - Información de la aplicación'),
                Text('• Y otras librerías de código abierto'),
                SizedBox(height: 10),
                Text(
                  'Todas las licencias están disponibles en los repositorios oficiales de cada proyecto.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    return Drawer(
      child: ListView(
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: Text(
              "${usuario.rol}",
              softWrap: true,
              overflow: TextOverflow.clip,
            ),
            accountEmail: Text(usuario.email ?? ''),
          ),
          ListTile(
            leading: const Icon(FontAwesomeIcons.rectangleList),
            title: const Text('Analisis'),
            onTap: () {
              Navigator.of(context).popUntil(ModalRoute.withName('/'));
            },
          ),
          ListTile(
            leading: const Icon(FontAwesomeIcons.circleQuestion),
            title: const Text('Solicitudes'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ListadoSolicitudesPage(usuario: usuario),
                ),
              );
            },
          ),
          /*
          ListTile(
            leading: new Icon(FontAwesomeIcons.list),
            title: new Text('Conteos'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListadoConteosPage(usuario: usuario)
                ),
              );
            },
          ),*/
          ListTile(
            leading: const Icon(FontAwesomeIcons.key),
            title: const Text('Cambio de contraseña'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PasswordChangePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              await securityBloc.logout();
              // Navegar a la pantalla de login limpiando toda la pila de navegación
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const HomePage()),
                (route) => false,
              );
            },
          ),
          const Divider(),
          FutureBuilder<String>(
            future: AppBlocProvider.versionBlocOf(context).getCurrentVersion(),
            builder: (context, snapshot) {
              return ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Acerca de'),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Row(
                          children: [
                            Image.asset(
                              'assets/icons/icon.png',
                              width: 40,
                              height: 40,
                            ),
                            const SizedBox(width: 10),
                            const Text('Smart RAEE'),
                          ],
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Versión: ${snapshot.data ?? 'Cargando...'}'),
                            const SizedBox(height: 10),
                            const Text(
                              'Sistema de Gestión de Residuos de Aparatos Eléctricos y Electrónicos',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('Desarrollado por EcoComputo'),
                            const SizedBox(height: 10),
                            const Text(
                              '© 2024 EcoComputo. Todos los derechos reservados.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('Cerrar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _showLicensesDialog(context);
                            },
                            child: const Text('Ver Licencias'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
