class UserModel {
  final String id;
  final String phoneNumber;
  final String userType; // 'caregiver' ou 'patient'
  final String? name;
  final DateTime createdAt;
  final String? linkedPatientId; // Para pacientes vinculados

  UserModel({
    required this.id,
    required this.phoneNumber,
    required this.userType,
    this.name,
    required this.createdAt,
    this.linkedPatientId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'userType': userType,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'linkedPatientId': linkedPatientId,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      userType: map['userType'] ?? '',
      name: map['name'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      linkedPatientId: map['linkedPatientId'],
    );
  }

  UserModel copyWith({
    String? id,
    String? phoneNumber,
    String? userType,
    String? name,
    DateTime? createdAt,
    String? linkedPatientId,
  }) {
    return UserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      userType: userType ?? this.userType,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      linkedPatientId: linkedPatientId ?? this.linkedPatientId,
    );
  }
}

