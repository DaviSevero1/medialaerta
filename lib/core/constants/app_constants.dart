class AppConstants {
  // Collections do Firestore
  static const String usersCollection = 'users';
  static const String patientsCollection = 'patients';
  static const String medicinesCollection = 'medicines';
  static const String medicationRecordsCollection = 'medication_records';
  static const String linkCodesCollection = 'link_codes';
  
  // Tipos de usuário
  static const String userTypeCaregiver = 'caregiver';
  static const String userTypePatient = 'patient';
  
  // Status de tomada
  static const String statusTaken = 'taken';
  static const String statusDelayed = 'delayed';
  static const String statusMissed = 'missed';
  
  // Dias da semana
  static const List<String> weekDays = [
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo',
  ];
}

