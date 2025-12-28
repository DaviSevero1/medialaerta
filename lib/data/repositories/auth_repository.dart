import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  
  bool get isFirebaseInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  FirebaseAuth get _authInstance {
    if (!isFirebaseInitialized) {
      throw Exception('Firebase não está inicializado. Configure o Firebase primeiro.');
    }
    return _auth ??= FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestoreInstance {
    if (!isFirebaseInitialized) {
      throw Exception('Firebase não está inicializado. Configure o Firebase primeiro.');
    }
    return _firestore ??= FirebaseFirestore.instance;
  }

  User? get currentUser {
    try {
      return _authInstance.currentUser;
    } catch (e) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    try {
      return _authInstance.authStateChanges();
    } catch (e) {
      return Stream.value(null);
    }
  }

  Future<UserModel?> signInWithPhoneNumber(String phoneNumber) async {
    if (!isFirebaseInitialized) {
      throw Exception('Firebase não está configurado. Configure o Firebase para usar esta funcionalidade.');
    }
    
    try {
      // Verificar se o usuário existe no Firestore
      final userQuery = await _firestoreInstance
          .collection(AppConstants.usersCollection)
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return null;
      }

      final userData = userQuery.docs.first.data();
      return UserModel.fromMap(userData);
    } catch (e) {
      throw Exception('Erro ao fazer login: $e');
    }
  }

  Future<UserModel> createUser({
    required String phoneNumber,
    required String userType,
    String? name,
    String? linkedPatientId,
  }) async {
    if (!isFirebaseInitialized) {
      throw Exception('Firebase não está configurado. Configure o Firebase para usar esta funcionalidade.');
    }
    
    try {
      final userDoc = _firestoreInstance.collection(AppConstants.usersCollection).doc();
      
      final userModel = UserModel(
        id: userDoc.id,
        phoneNumber: phoneNumber,
        userType: userType,
        name: name,
        createdAt: DateTime.now(),
        linkedPatientId: linkedPatientId,
      );

      await userDoc.set(userModel.toMap());
      return userModel;
    } catch (e) {
      throw Exception('Erro ao criar usuário: $e');
    }
  }

  Future<UserModel?> getUserById(String userId) async {
    if (!isFirebaseInitialized) {
      return null;
    }
    
    try {
      final doc = await _firestoreInstance
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      throw Exception('Erro ao buscar usuário: $e');
    }
  }

  Future<void> updateUser(UserModel user) async {
    if (!isFirebaseInitialized) {
      throw Exception('Firebase não está configurado. Configure o Firebase para usar esta funcionalidade.');
    }
    
    try {
      await _firestoreInstance
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .update(user.toMap());
    } catch (e) {
      throw Exception('Erro ao atualizar usuário: $e');
    }
  }

  Future<void> signOut() async {
    if (!isFirebaseInitialized) {
      return;
    }
    
    try {
      await _authInstance.signOut();
    } catch (e) {
      // Ignorar erro se Firebase não estiver configurado
    }
  }
}

