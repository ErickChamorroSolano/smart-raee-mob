import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  print('🔍 Creando usuario en Firebase Auth...');

  try {
    const email = 'proyectos@ecocomputo.com';
    const password = 'Proyectos123';

    print('📧 Email: $email');
    print('🔑 Contraseña: $password');

    // Intentar crear el usuario
    final userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);

    print('✅ Usuario creado exitosamente!');
    print('👤 UID: ${userCredential.user?.uid}');
    print('📧 Email: ${userCredential.user?.email}');
    print('✅ Email verificado: ${userCredential.user?.emailVerified}');

    // Cerrar sesión después de crear
    await FirebaseAuth.instance.signOut();
    print('🚪 Sesión cerrada');
  } on FirebaseAuthException catch (e) {
    print('❌ Error: ${e.code}');
    print('📝 Mensaje: ${e.message}');

    if (e.code == 'email-already-in-use') {
      print('✅ El usuario ya existe, probando autenticación...');

      try {
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: 'proyectos@ecocomputo.com',
              password: 'Proyectos123',
            );

        print('✅ Autenticación exitosa!');
        print('👤 UID: ${userCredential.user?.uid}');

        await FirebaseAuth.instance.signOut();
        print('🚪 Sesión cerrada');
      } catch (authError) {
        print('❌ Error de autenticación: $authError');
      }
    } else if (e.code == 'weak-password') {
      print('💡 La contraseña es muy débil');
    } else if (e.code == 'invalid-email') {
      print('💡 El email no es válido');
    }
  } catch (e) {
    print('❌ Error inesperado: $e');
  }
}
