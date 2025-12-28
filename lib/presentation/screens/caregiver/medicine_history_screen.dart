import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/patient_model.dart';
import '../../providers/medication_record_provider.dart';
import '../../../core/constants/app_constants.dart';
import 'package:intl/intl.dart';

class MedicineHistoryScreen extends StatefulWidget {
  final PatientModel patient;

  const MedicineHistoryScreen({super.key, required this.patient});

  @override
  State<MedicineHistoryScreen> createState() => _MedicineHistoryScreenState();
}

class _MedicineHistoryScreenState extends State<MedicineHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRecords();
    });
  }

  void _loadRecords() {
    final recordProvider = Provider.of<MedicationRecordProvider>(context, listen: false);
    final startDate = DateTime.now().subtract(const Duration(days: 30));
    recordProvider.loadRecords(widget.patient.id, startDate: startDate);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusTaken:
        return Colors.green;
      case AppConstants.statusDelayed:
        return Colors.orange;
      case AppConstants.statusMissed:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case AppConstants.statusTaken:
        return 'Tomou';
      case AppConstants.statusDelayed:
        return 'Atrasou';
      case AppConstants.statusMissed:
        return 'Não Tomou';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Histórico - ${widget.patient.name}'),
      ),
      body: Consumer<MedicationRecordProvider>(
        builder: (context, recordProvider, _) {
          if (recordProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (recordProvider.records.isEmpty) {
            return const Center(
              child: Text('Nenhum registro encontrado'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadRecords();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: recordProvider.records.length,
              itemBuilder: (context, index) {
                final record = recordProvider.records[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(record.status),
                      child: Icon(
                        record.status == AppConstants.statusTaken
                            ? Icons.check
                            : record.status == AppConstants.statusDelayed
                                ? Icons.schedule
                                : Icons.close,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(record.scheduledTime),
                    ),
                    subtitle: record.takenTime != null
                        ? Text('Tomado em: ${DateFormat('HH:mm').format(record.takenTime!)}')
                        : null,
                    trailing: Chip(
                      label: Text(
                        _getStatusText(record.status),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      backgroundColor: _getStatusColor(record.status),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

