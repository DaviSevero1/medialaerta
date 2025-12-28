import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/patient_model.dart';
import '../../domain/models/link_code_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/firebase_helper.dart';

class PatientRepository {
  final _uuid = const Uuid();
  
  FirebaseFirestore get _firestore => FirebaseHelper.firestore;

  Future<PatientModel> createPatient({
    required String caregiverId,
    required String name,
    required String phoneNumber,
  }) async {
    try {
      final patientId = _uuid.v4();
      final linkCode = _generateLinkCode();

      final patient = PatientModel(
        id: patientId,
        caregiverId: caregiverId,
        name: name,
        phoneNumber: phoneNumber,
        linkCode: linkCode,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.patientsCollection)
          .doc(patientId)
          .set(patient.toMap());

      // Criar código de vínculo
      final linkCodeModel = LinkCodeModel(
        code: linkCode,
        patientId: patientId,
        caregiverId: caregiverId,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      );

      await _firestore
          .collection(AppConstants.linkCodesCollection)
          .doc(linkCode)
          .set(linkCodeModel.toMap());

      return patient;
    } catch (e) {
      throw Exception('Erro ao criar paciente: $e');
    }
  }

  Future<List<PatientModel>> getPatientsByCaregiver(String caregiverId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.patientsCollection)
          .where('caregiverId', isEqualTo: caregiverId)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => PatientModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Erro ao buscar pacientes: $e');
    }
  }

  Stream<List<PatientModel>> streamPatientsByCaregiver(String caregiverId) {
    return _firestore
        .collection(AppConstants.patientsCollection)
        .where('caregiverId', isEqualTo: caregiverId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PatientModel.fromMap(doc.data()))
            .toList());
  }

  Future<PatientModel?> getPatientById(String patientId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.patientsCollection)
          .doc(patientId)
          .get();

      if (!doc.exists) return null;
      return PatientModel.fromMap(doc.data()!);
    } catch (e) {
      throw Exception('Erro ao buscar paciente: $e');
    }
  }

  Future<PatientModel?> getPatientByLinkCode(String linkCode) async {
    try {
      final linkDoc = await _firestore
          .collection(AppConstants.linkCodesCollection)
          .doc(linkCode)
          .get();

      if (!linkDoc.exists) return null;

      final linkData = LinkCodeModel.fromMap(linkDoc.data()!);
      if (!linkData.isValid) return null;

      return await getPatientById(linkData.patientId);
    } catch (e) {
      throw Exception('Erro ao buscar paciente por código: $e');
    }
  }

  Future<void> updatePatient(PatientModel patient) async {
    try {
      await _firestore
          .collection(AppConstants.patientsCollection)
          .doc(patient.id)
          .update(patient.toMap());
    } catch (e) {
      throw Exception('Erro ao atualizar paciente: $e');
    }
  }

  Future<void> deletePatient(String patientId) async {
    try {
      await _firestore
          .collection(AppConstants.patientsCollection)
          .doc(patientId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Erro ao deletar paciente: $e');
    }
  }

  Future<bool> validateLinkCode(String linkCode) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.linkCodesCollection)
          .doc(linkCode)
          .get();

      if (!doc.exists) return false;

      final linkData = LinkCodeModel.fromMap(doc.data()!);
      return linkData.isValid;
    } catch (e) {
      return false;
    }
  }

  Future<void> markLinkCodeAsUsed(String linkCode) async {
    try {
      await _firestore
          .collection(AppConstants.linkCodesCollection)
          .doc(linkCode)
          .update({'isUsed': true});
    } catch (e) {
      throw Exception('Erro ao marcar código como usado: $e');
    }
  }

  String _generateLinkCode() {
    // Gera código de 6 dígitos
    return (100000 + (DateTime.now().millisecondsSinceEpoch % 900000))
        .toString();
  }
}

