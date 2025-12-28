class PatientModel {
  final String id;
  final String caregiverId;
  final String name;
  final String phoneNumber;
  final String linkCode;
  final DateTime createdAt;
  final bool isActive;

  PatientModel({
    required this.id,
    required this.caregiverId,
    required this.name,
    required this.phoneNumber,
    required this.linkCode,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'caregiverId': caregiverId,
      'name': name,
      'phoneNumber': phoneNumber,
      'linkCode': linkCode,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] ?? '',
      caregiverId: map['caregiverId'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      linkCode: map['linkCode'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }
}

