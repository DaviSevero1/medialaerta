import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseHelper {
  static bool get isInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static FirebaseFirestore get firestore {
    if (!isInitialized) {
      throw Exception('Firebase não está inicializado. Configure o Firebase primeiro.');
    }
    return FirebaseFirestore.instance;
  }

  static void checkInitialized() {
    if (!isInitialized) {
      throw Exception('Firebase não está configurado. Configure o Firebase para usar esta funcionalidade.');
    }
  }
}

