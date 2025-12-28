import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../domain/models/medicine_model.dart';
import '../../data/repositories/medicine_repository.dart';
import '../../data/services/notification_service.dart';

class MedicineProvider with ChangeNotifier {
  final MedicineRepository _medicineRepository = MedicineRepository();
  final NotificationService _notificationService = NotificationService();
  
  List<MedicineModel> _medicines = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MedicineModel> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMedicines(String patientId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _medicines = await _medicineRepository.getMedicinesByPatient(patientId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<MedicineModel>> streamMedicines(String patientId) {
    return _medicineRepository.streamMedicinesByPatient(patientId);
  }

  Future<MedicineModel?> createMedicine({
    required String patientId,
    required String name,
    required String dosage,
    required List<String> times,
    required List<int> weekDays,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final medicine = await _medicineRepository.createMedicine(
        patientId: patientId,
        name: name,
        dosage: dosage,
        times: times,
        weekDays: weekDays,
      );

      _medicines.add(medicine);
      
      // Agendar notificações
      await _notificationService.scheduleMedicineNotifications(medicine, patientId);
      
      _isLoading = false;
      notifyListeners();
      return medicine;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateMedicine(MedicineModel medicine) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _medicineRepository.updateMedicine(medicine);
      
      final index = _medicines.indexWhere((m) => m.id == medicine.id);
      if (index != -1) {
        _medicines[index] = medicine;
      }
      
      // Reagendar notificações
      await _notificationService.scheduleMedicineNotifications(medicine, medicine.patientId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteMedicine(String medicineId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _medicineRepository.deleteMedicine(medicineId);
      await _notificationService.cancelMedicineNotifications(medicineId);
      _medicines.removeWhere((m) => m.id == medicineId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  MedicineModel? getNextMedicine(String patientId) {
    final now = DateTime.now();
    final currentWeekDay = now.weekday - 1;
    final currentTime = TimeOfDay.fromDateTime(now);

    MedicineModel? nextMedicine;
    DateTime? nextTime;

    for (final medicine in _medicines.where((m) => m.patientId == patientId && m.isActive)) {
      for (final timeStr in medicine.times) {
        final timeParts = timeStr.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final time = TimeOfDay(hour: hour, minute: minute);

        for (final weekDay in medicine.weekDays) {
          var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
          var daysToAdd = (weekDay - currentWeekDay) % 7;

          if (daysToAdd == 0 && (time.hour < currentTime.hour || 
              (time.hour == currentTime.hour && time.minute < currentTime.minute))) {
            daysToAdd = 7;
          }

          scheduledDate = scheduledDate.add(Duration(days: daysToAdd));

                if (nextTime == null || scheduledDate.isBefore(nextTime)) {
                  nextTime = scheduledDate;
                  nextMedicine = medicine;
                }
        }
      }
    }

    return nextMedicine;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

