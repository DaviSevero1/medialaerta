class MedicineModel {
  final String id;
  final String patientId;
  final String name;
  final String dosage;
  final List<String> times; // Horários no formato "HH:mm"
  final List<int> weekDays; // 0 = Segunda, 6 = Domingo
  final DateTime createdAt;
  final bool isActive;

  MedicineModel({
    required this.id,
    required this.patientId,
    required this.name,
    required this.dosage,
    required this.times,
    required this.weekDays,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'name': name,
      'dosage': dosage,
      'times': times,
      'weekDays': weekDays,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory MedicineModel.fromMap(Map<String, dynamic> map) {
    return MedicineModel(
      id: map['id'] ?? '',
      patientId: map['patientId'] ?? '',
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      times: List<String>.from(map['times'] ?? []),
      weekDays: List<int>.from(map['weekDays'] ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  MedicineModel copyWith({
    String? id,
    String? patientId,
    String? name,
    String? dosage,
    List<String>? times,
    List<int>? weekDays,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      times: times ?? this.times,
      weekDays: weekDays ?? this.weekDays,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

