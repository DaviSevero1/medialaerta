import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/patient_model.dart';
import '../../providers/medicine_provider.dart';
import '../../../core/constants/app_constants.dart';

class AddMedicineScreen extends StatefulWidget {
  final PatientModel patient;

  const AddMedicineScreen({super.key, required this.patient});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _timeController = TextEditingController();
  
  List<String> _times = [];
  List<int> _selectedWeekDays = [];

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _addTime() {
    final time = _timeController.text.trim();
    if (time.isNotEmpty && !_times.contains(time)) {
      setState(() {
        _times.add(time);
        _timeController.clear();
      });
    }
  }

  void _removeTime(String time) {
    setState(() {
      _times.remove(time);
    });
  }

  void _toggleWeekDay(int day) {
    setState(() {
      if (_selectedWeekDays.contains(day)) {
        _selectedWeekDays.remove(day);
      } else {
        _selectedWeekDays.add(day);
      }
    });
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos um horário')),
      );
      return;
    }
    if (_selectedWeekDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione pelo menos um dia da semana')),
      );
      return;
    }

    final medicineProvider = Provider.of<MedicineProvider>(context, listen: false);

    final medicine = await medicineProvider.createMedicine(
      patientId: widget.patient.id,
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      times: _times,
      weekDays: _selectedWeekDays,
    );

    if (medicine != null && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(medicineProvider.errorMessage ?? 'Erro ao criar remédio'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Remédio'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Remédio',
                  prefixIcon: Icon(Icons.medication),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Digite o nome do remédio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dosagem',
                  hintText: 'Ex: 1 comprimido, 5ml',
                  prefixIcon: Icon(Icons.science),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Digite a dosagem';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Horários',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _timeController,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        hintText: 'HH:mm',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addTime,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _times.map((time) {
                  return Chip(
                    label: Text(time),
                    onDeleted: () => _removeTime(time),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Text(
                'Dias da Semana',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(7, (index) {
                  final isSelected = _selectedWeekDays.contains(index);
                  return FilterChip(
                    label: Text(AppConstants.weekDays[index]),
                    selected: isSelected,
                    onSelected: (_) => _toggleWeekDay(index),
                  );
                }),
              ),
              const SizedBox(height: 32),
              Consumer<MedicineProvider>(
                builder: (context, medicineProvider, _) {
                  return ElevatedButton(
                    onPressed: medicineProvider.isLoading ? null : _saveMedicine,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue,
                    ),
                    child: medicineProvider.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SALVAR',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

