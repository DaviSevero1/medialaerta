import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/patient_model.dart';
import '../../providers/medicine_provider.dart';
import 'add_medicine_screen.dart';
import 'medicine_history_screen.dart';

class PatientListScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientListScreen({super.key, required this.patient});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMedicines();
    });
  }

  void _loadMedicines() {
    final medicineProvider = Provider.of<MedicineProvider>(context, listen: false);
    // Carregar inicialmente
    medicineProvider.loadMedicines(widget.patient.id);
    
    // Escutar mudanças em tempo real
    medicineProvider.streamMedicines(widget.patient.id).listen((medicines) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.patient.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MedicineHistoryScreen(patient: widget.patient),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Código de Vínculo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        widget.patient.linkCode,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<MedicineProvider>(
              builder: (context, medicineProvider, _) {
                if (medicineProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (medicineProvider.medicines.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.medication_outlined,
                            size: 80, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'Nenhum remédio cadastrado',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _navigateToAddMedicine(),
                          icon: const Icon(Icons.add),
                          label: const Text('Adicionar Primeiro Remédio'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _loadMedicines();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: medicineProvider.medicines.length,
                    itemBuilder: (context, index) {
                      final medicine = medicineProvider.medicines[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.red,
                            child: Icon(Icons.medication, color: Colors.white),
                          ),
                          title: Text(
                            medicine.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Dosagem: ${medicine.dosage}'),
                              Text(
                                'Horários: ${medicine.times.join(", ")}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Editar'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Remover'),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteMedicine(medicine.id);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddMedicine,
        icon: const Icon(Icons.add),
        label: const Text('Novo Remédio'),
      ),
    );
  }

  void _navigateToAddMedicine() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicineScreen(patient: widget.patient),
      ),
    );
  }

  void _deleteMedicine(String medicineId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover Remédio'),
        content: const Text('Tem certeza que deseja remover este remédio?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<MedicineProvider>(context, listen: false)
                  .deleteMedicine(medicineId);
              Navigator.of(context).pop();
            },
            child: const Text('Remover', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

