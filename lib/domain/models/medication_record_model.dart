class MedicationRecordModel {
  final String id;
  final String medicineId;
  final String patientId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final String status; // 'taken', 'delayed', 'missed'
  final DateTime createdAt;

  MedicationRecordModel({
    required this.id,
    required this.medicineId,
    required this.patientId,
    required this.scheduledTime,
    this.takenTime,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'patientId': patientId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'takenTime': takenTime?.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MedicationRecordModel.fromMap(Map<String, dynamic> map) {
    return MedicationRecordModel(
      id: map['id'] ?? '',
      medicineId: map['medicineId'] ?? '',
      patientId: map['patientId'] ?? '',
      scheduledTime: map['scheduledTime'] != null
          ? DateTime.parse(map['scheduledTime'])
          : DateTime.now(),
      takenTime: map['takenTime'] != null
          ? DateTime.parse(map['takenTime'])
          : null,
      status: map['status'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

