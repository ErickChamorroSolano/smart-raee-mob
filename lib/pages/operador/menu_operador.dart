import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/model/Usuario.dart';
import 'package:araee/pages/home/home.dart';
//import 'package:araee/pages/login.dart';
import 'package:araee/pages/operador/listado_conteos.dart';
import 'package:araee/pages/operador/listado_muestras_operador.dart';
import 'package:araee/pages/operador/listado_solicitudes.dart';
import 'package:araee/provider/AppBlocProvider.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../password.dart';

class MenuOperadorPage extends StatelessWidget {
  final Usuario usuario;

  const MenuOperadorPage({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    final SecurityBloc securityBloc = AppBlocProvider.securityBlocOf(context);
    final gestorData = usuario.gestor?.data() as Map<String, dynamic>?;
    return Drawer(
      child: ListView(
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: Text(
              "${gestorData?['razonSocial'] ?? ''} (${usuario.rol})",
              softWrap: true,
              overflow: TextOverflow.clip,
            ),
            accountEmail: Text(usuario.email ?? ''),
          ),
          ListTile(
            leading: const Icon(FontAwesomeIcons.fax),
            title: const Text('Contar'),
            onTap: () {
              Navigator.of(context).popUntil(ModalRoute.withName('/'));
            },
          ),
          ListTile(
            leading: const Icon(FontAwesomeIcons.list),
            title: const Text('Conteos'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListadoConteosPage(usuario: usuario),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(FontAwesomeIcons.rectangleList),
            title: const Text('Muestras'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ListadoMuestrasOperadorPage(usuario: usuario),
                ),
              );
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
          ListTile(
            leading: const Icon(FontAwesomeIcons.key),
            title: const Text('Cambio de contraseña'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PasswordChangePage(),
                ),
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
              return AboutListTile(
                icon: const Icon(Icons.info_outline),
                applicationLegalese:
                    '© 2024 EcoComputo. Todos los derechos reservados.',
                applicationIcon: const Image(
                  image: AssetImage('assets/icons/icon.png'),
                  width: 60.0,
                  height: 60.0,
                  color: null,
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                ),
                applicationVersion:
                    'Versión: ${snapshot.data ?? 'Cargando...'}',
                aboutBoxChildren: [
                  const SizedBox(height: 10),
                  const Text(
                    'Smart RAEE - Sistema de Gestión de Residuos de Aparatos Eléctricos y Electrónicos',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Desarrollado por EcoComputo',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
