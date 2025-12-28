import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/medication_record_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/firebase_helper.dart';

class MedicationRecordRepository {
  final _uuid = const Uuid();
  
  FirebaseFirestore get _firestore => FirebaseHelper.firestore;

  Future<MedicationRecordModel> createRecord({
    required String medicineId,
    required String patientId,
    required DateTime scheduledTime,
    required String status,
  }) async {
    try {
      final recordId = _uuid.v4();

      final record = MedicationRecordModel(
        id: recordId,
        medicineId: medicineId,
        patientId: patientId,
        scheduledTime: scheduledTime,
        status: status,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.medicationRecordsCollection)
          .doc(recordId)
          .set(record.toMap());

      return record;
    } catch (e) {
      throw Exception('Erro ao criar registro: $e');
    }
  }

  Future<void> updateRecordStatus({
    required String recordId,
    required String status,
    DateTime? takenTime,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': status,
      };

      if (takenTime != null) {
        updateData['takenTime'] = takenTime.toIso8601String();
      }

      await _firestore
          .collection(AppConstants.medicationRecordsCollection)
          .doc(recordId)
          .update(updateData);
    } catch (e) {
      throw Exception('Erro ao atualizar registro: $e');
    }
  }

  Future<List<MedicationRecordModel>> getRecordsByPatient(
    String patientId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore
          .collection(AppConstants.medicationRecordsCollection)
          .where('patientId', isEqualTo: patientId);

      if (startDate != null) {
        query = query.where('scheduledTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('scheduledTime',
            isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.orderBy('scheduledTime', descending: true).get();

      return snapshot.docs
          .map((doc) => MedicationRecordModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Erro ao buscar registros: $e');
    }
  }

  Stream<List<MedicationRecordModel>> streamRecordsByPatient(String patientId) {
    return _firestore
        .collection(AppConstants.medicationRecordsCollection)
        .where('patientId', isEqualTo: patientId)
        .orderBy('scheduledTime', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MedicationRecordModel.fromMap(doc.data()))
            .toList());
  }
}

