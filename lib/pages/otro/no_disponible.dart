import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NoDisponiblePage extends StatelessWidget {
  const NoDisponiblePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Smart RAEE - No disponible")),
      body: ListView(
        padding: const EdgeInsets.all(15.0),
        children: <Widget>[
          Text("Uppps!!", style: Theme.of(context).textTheme.headlineMedium),
          const Divider(height: 50),
          const Text(
            "Su perfil de usuario no fue diseñado para la aplicación movil, debe acceder por medio de la web. Contacte a su administrador para más información",
            textAlign: TextAlign.justify,
          ),
          const Divider(),
          ElevatedButton(
            child: Text(
              "Salir",
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: Colors.white),
            ),
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
    );
  }
}
