import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/medicine_provider.dart';
import '../../providers/medication_record_provider.dart';
import '../../../data/services/notification_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/models/medicine_model.dart';
import 'package:intl/intl.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final medicineProvider = Provider.of<MedicineProvider>(
      context,
      listen: false,
    );
    final notificationService = NotificationService();

    // Solicitar permissões
    await notificationService.initialize();
    await notificationService.requestPermissions();

    // Carregar remédios
    if (authProvider.currentUser?.linkedPatientId != null) {
      final patientId = authProvider.currentUser!.linkedPatientId!;

      // Carregar inicialmente
      await medicineProvider.loadMedicines(patientId);

      // Agendar notificações para todos os remédios
      for (final medicine in medicineProvider.medicines) {
        await notificationService.scheduleMedicineNotifications(
          medicine,
          patientId,
        );
      }

      // Escutar mudanças em tempo real e reagendar notificações
      medicineProvider.streamMedicines(patientId).listen((medicines) async {
        // Cancelar todas as notificações antigas
        await notificationService.cancelAllNotifications();

        // Agendar novas notificações
        for (final medicine in medicines) {
          await notificationService.scheduleMedicineNotifications(
            medicine,
            patientId,
          );
        }

        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  Future<void> _markAsTaken(MedicineModel medicine) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final recordProvider = Provider.of<MedicationRecordProvider>(
      context,
      listen: false,
    );
    final medicineProvider = Provider.of<MedicineProvider>(
      context,
      listen: false,
    );
    final notificationService = NotificationService();

    if (authProvider.currentUser?.linkedPatientId == null) return;

    try {
      // Criar registro de tomada
      final scheduledTime = DateTime.now();
      final record = await recordProvider.createRecord(
        medicineId: medicine.id,
        patientId: authProvider.currentUser!.linkedPatientId!,
        scheduledTime: scheduledTime,
        status: AppConstants.statusTaken,
      );

      await recordProvider.markAsTaken(record.id);

      // Cancelar notificação deste remédio para este horário
      await notificationService.cancelMedicineNotifications(medicine.id);

      // Recarregar remédios para atualizar a tela
      final patientId = authProvider.currentUser!.linkedPatientId!;
      await medicineProvider.loadMedicines(patientId);

      // Reagendar notificações (para próximos horários)
      for (final med in medicineProvider.medicines) {
        await notificationService.scheduleMedicineNotifications(med, patientId);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Remédio registrado como tomado!'),
            backgroundColor: Colors.green,
          ),
        );
        // Forçar atualização da UI
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _markAsDelayed(MedicineModel medicine) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final recordProvider = Provider.of<MedicationRecordProvider>(
      context,
      listen: false,
    );
    final medicineProvider = Provider.of<MedicineProvider>(
      context,
      listen: false,
    );
    final notificationService = NotificationService();

    if (authProvider.currentUser?.linkedPatientId == null) return;

    try {
      // Criar registro de atraso
      final scheduledTime = DateTime.now();
      final record = await recordProvider.createRecord(
        medicineId: medicine.id,
        patientId: authProvider.currentUser!.linkedPatientId!,
        scheduledTime: scheduledTime,
        status: AppConstants.statusDelayed,
      );

      await recordProvider.markAsDelayed(record.id);

      // Cancelar notificação deste remédio para este horário
      await notificationService.cancelMedicineNotifications(medicine.id);
      // TODO: Implementar reagendamento para 30 minutos depois
      // Por enquanto, apenas cancela a atual

      // Recarregar remédios
      final patientId = authProvider.currentUser!.linkedPatientId!;
      await medicineProvider.loadMedicines(patientId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lembrete adiado'),
            backgroundColor: Colors.orange,
          ),
        );
        // Forçar atualização da UI
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer2<AuthProvider, MedicineProvider>(
          builder: (context, authProvider, medicineProvider, _) {
            if (authProvider.currentUser?.linkedPatientId == null) {
              return const Center(child: Text('Paciente não vinculado'));
            }

            final nextMedicine = medicineProvider.getNextMedicine(
              authProvider.currentUser!.linkedPatientId!,
            );

            if (nextMedicine == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 100,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Nenhum remédio agendado',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Você está em dia!',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            // Calcular próximo horário
            final now = DateTime.now();
            final currentWeekDay = now.weekday - 1;
            DateTime? nextTime;

            for (final timeStr in nextMedicine.times) {
              final timeParts = timeStr.split(':');
              final hour = int.parse(timeParts[0]);
              final minute = int.parse(timeParts[1]);

              for (final weekDay in nextMedicine.weekDays) {
                var scheduledDate = DateTime(
                  now.year,
                  now.month,
                  now.day,
                  hour,
                  minute,
                );
                var daysToAdd = (weekDay - currentWeekDay) % 7;

                if (daysToAdd == 0 && scheduledDate.isBefore(now)) {
                  daysToAdd = 7;
                }

                scheduledDate = scheduledDate.add(Duration(days: daysToAdd));

                if (nextTime == null || scheduledDate.isBefore(nextTime)) {
                  nextTime = scheduledDate;
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.medication, size: 120, color: Colors.red),
                  const SizedBox(height: 32),
                  const Text(
                    'Próximo Remédio',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red, width: 3),
                    ),
                    child: Column(
                      children: [
                        Text(
                          nextMedicine.name,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          nextMedicine.dosage,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.access_time, size: 32),
                            const SizedBox(width: 8),
                            Text(
                              nextTime != null
                                  ? DateFormat('HH:mm').format(nextTime)
                                  : 'Agora',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    height: 80,
                    child: ElevatedButton(
                      onPressed: () => _markAsTaken(nextMedicine),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'TOMEI',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 80,
                    child: OutlinedButton(
                      onPressed: () => _markAsDelayed(nextMedicine),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.orange, width: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'LEMBRAR DEPOIS',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
