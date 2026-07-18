// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vocab_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<VocabModel>> getVocab(String languageId) async {
    final snapshot = await _db
        .collection('languages')
        .doc(languageId)
        .collection('vocab')
        .get();

    return snapshot.docs
        .map((doc) => VocabModel(
              text: doc['text'],
              roman: doc['roman'],
            ))
        .toList();
  }
}
