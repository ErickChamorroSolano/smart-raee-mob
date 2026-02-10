import 'package:cloud_firestore/cloud_firestore.dart';

class AparatoService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> streamAparatos() {
    return _db
        .collection('aparato')
        .orderBy('nombre')
        .snapshots();
  }
}