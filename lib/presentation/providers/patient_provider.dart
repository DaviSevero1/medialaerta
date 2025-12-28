import 'package:flutter/foundation.dart';
import '../../domain/models/patient_model.dart';
import '../../data/repositories/patient_repository.dart';

class PatientProvider with ChangeNotifier {
  final PatientRepository _patientRepository = PatientRepository();
  
  List<PatientModel> _patients = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadPatients(String caregiverId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _patients = await _patientRepository.getPatientsByCaregiver(caregiverId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<PatientModel>> streamPatients(String caregiverId) {
    return _patientRepository.streamPatientsByCaregiver(caregiverId);
  }

  Future<PatientModel?> createPatient({
    required String caregiverId,
    required String name,
    required String phoneNumber,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final patient = await _patientRepository.createPatient(
        caregiverId: caregiverId,
        name: name,
        phoneNumber: phoneNumber,
      );

      _patients.add(patient);
      _isLoading = false;
      notifyListeners();
      return patient;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<PatientModel?> getPatientByLinkCode(String linkCode) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final patient = await _patientRepository.getPatientByLinkCode(linkCode);
      
      _isLoading = false;
      notifyListeners();
      return patient;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> validateLinkCode(String linkCode) async {
    return await _patientRepository.validateLinkCode(linkCode);
  }

  Future<void> markLinkCodeAsUsed(String linkCode) async {
    await _patientRepository.markLinkCodeAsUsed(linkCode);
  }

  Future<void> deletePatient(String patientId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _patientRepository.deletePatient(patientId);
      _patients.removeWhere((p) => p.id == patientId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

