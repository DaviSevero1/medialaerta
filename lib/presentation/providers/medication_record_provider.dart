import 'package:flutter/foundation.dart';
import '../../domain/models/medication_record_model.dart';
import '../../data/repositories/medication_record_repository.dart';
import '../../core/constants/app_constants.dart';

class MedicationRecordProvider with ChangeNotifier {
  final MedicationRecordRepository _recordRepository = MedicationRecordRepository();
  
  List<MedicationRecordModel> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MedicationRecordModel> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRecords(String patientId, {DateTime? startDate, DateTime? endDate}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _records = await _recordRepository.getRecordsByPatient(
        patientId,
        startDate: startDate,
        endDate: endDate,
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<MedicationRecordModel>> streamRecords(String patientId) {
    return _recordRepository.streamRecordsByPatient(patientId);
  }

  Future<bool> markAsTaken(String recordId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _recordRepository.updateRecordStatus(
        recordId: recordId,
        status: AppConstants.statusTaken,
        takenTime: DateTime.now(),
      );

      final index = _records.indexWhere((r) => r.id == recordId);
      if (index != -1) {
        _records[index] = MedicationRecordModel(
          id: _records[index].id,
          medicineId: _records[index].medicineId,
          patientId: _records[index].patientId,
          scheduledTime: _records[index].scheduledTime,
          takenTime: DateTime.now(),
          status: AppConstants.statusTaken,
          createdAt: _records[index].createdAt,
        );
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAsDelayed(String recordId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _recordRepository.updateRecordStatus(
        recordId: recordId,
        status: AppConstants.statusDelayed,
      );

      final index = _records.indexWhere((r) => r.id == recordId);
      if (index != -1) {
        _records[index] = MedicationRecordModel(
          id: _records[index].id,
          medicineId: _records[index].medicineId,
          patientId: _records[index].patientId,
          scheduledTime: _records[index].scheduledTime,
          takenTime: _records[index].takenTime,
          status: AppConstants.statusDelayed,
          createdAt: _records[index].createdAt,
        );
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<MedicationRecordModel> createRecord({
    required String medicineId,
    required String patientId,
    required DateTime scheduledTime,
    required String status,
  }) async {
    return await _recordRepository.createRecord(
      medicineId: medicineId,
      patientId: patientId,
      scheduledTime: scheduledTime,
      status: status,
    );
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

