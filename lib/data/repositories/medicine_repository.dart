import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/medicine_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/firebase_helper.dart';

class MedicineRepository {
  final _uuid = const Uuid();
  
  FirebaseFirestore get _firestore => FirebaseHelper.firestore;

  Future<MedicineModel> createMedicine({
    required String patientId,
    required String name,
    required String dosage,
    required List<String> times,
    required List<int> weekDays,
  }) async {
    try {
      final medicineId = _uuid.v4();

      final medicine = MedicineModel(
        id: medicineId,
        patientId: patientId,
        name: name,
        dosage: dosage,
        times: times,
        weekDays: weekDays,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.medicinesCollection)
          .doc(medicineId)
          .set(medicine.toMap());

      return medicine;
    } catch (e) {
      throw Exception('Erro ao criar remédio: $e');
    }
  }

  Future<List<MedicineModel>> getMedicinesByPatient(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.medicinesCollection)
          .where('patientId', isEqualTo: patientId)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => MedicineModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Erro ao buscar remédios: $e');
    }
  }

  Stream<List<MedicineModel>> streamMedicinesByPatient(String patientId) {
    return _firestore
        .collection(AppConstants.medicinesCollection)
        .where('patientId', isEqualTo: patientId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MedicineModel.fromMap(doc.data()))
            .toList());
  }

  Future<MedicineModel?> getMedicineById(String medicineId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.medicinesCollection)
          .doc(medicineId)
          .get();

      if (!doc.exists) return null;
      return MedicineModel.fromMap(doc.data()!);
    } catch (e) {
      throw Exception('Erro ao buscar remédio: $e');
    }
  }

  Future<void> updateMedicine(MedicineModel medicine) async {
    try {
      await _firestore
          .collection(AppConstants.medicinesCollection)
          .doc(medicine.id)
          .update(medicine.toMap());
    } catch (e) {
      throw Exception('Erro ao atualizar remédio: $e');
    }
  }

  Future<void> deleteMedicine(String medicineId) async {
    try {
      await _firestore
          .collection(AppConstants.medicinesCollection)
          .doc(medicineId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Erro ao deletar remédio: $e');
    }
  }
}

