class LinkCodeModel {
  final String code;
  final String patientId;
  final String caregiverId;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isUsed;

  LinkCodeModel({
    required this.code,
    required this.patientId,
    required this.caregiverId,
    required this.createdAt,
    required this.expiresAt,
    this.isUsed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'patientId': patientId,
      'caregiverId': caregiverId,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'isUsed': isUsed,
    };
  }

  factory LinkCodeModel.fromMap(Map<String, dynamic> map) {
    return LinkCodeModel(
      code: map['code'] ?? '',
      patientId: map['patientId'] ?? '',
      caregiverId: map['caregiverId'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      expiresAt: map['expiresAt'] != null
          ? DateTime.parse(map['expiresAt'])
          : DateTime.now().add(const Duration(hours: 24)),
      isUsed: map['isUsed'] ?? false,
    );
  }

  bool get isValid => !isUsed && DateTime.now().isBefore(expiresAt);
}

