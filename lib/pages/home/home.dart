import 'package:flutter/material.dart';
import 'package:araee/bloc/VersionBloc.dart';
import 'package:araee/provider/AppBlocProvider.dart';

import '../login.dart';
import '../aparato/aparato_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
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
                        "Bienvenido",
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 40),
                      // 🔘 BOTÓN INICIAR SESIÓN
                      _homeStyleButton(
                        texto: 'INICIAR SESIÓN',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        },
                        icono: Icons.person
                      ),
                      const SizedBox(height: 16),
                      // 🔘 BOTÓN CONSULTA RAEE
                      _homeStyleButton(
                        texto: 'CONSULTA RAEE',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AparatoListPage(),
                            ),
                          );
                        },
                        icono: Icons.search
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

  /// 🔥 MISMO estilo del botón INGRESAR del LOGIN
  Widget _homeStyleButton({
  required String texto,
  required VoidCallback onPressed,
  IconData? icono,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF067a82),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              texto,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (icono != null)
              const SizedBox(width: 10),
              Icon(
                icono,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}