import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../../domain/models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import 'patient_home_screen.dart';

class PatientLoginScreen extends StatefulWidget {
  const PatientLoginScreen({super.key});

  @override
  State<PatientLoginScreen> createState() => _PatientLoginScreenState();
}

class _PatientLoginScreenState extends State<PatientLoginScreen> {
  final _phoneController = TextEditingController();
  final _linkCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    _linkCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final patientProvider = Provider.of<PatientProvider>(context, listen: false);

    final phoneNumber = _phoneController.text.trim();
    final linkCode = _linkCodeController.text.trim().isEmpty 
        ? null 
        : _linkCodeController.text.trim();

    try {
      // Tentar fazer login apenas com telefone (se usuário já existe)
      final loginSuccess = await authProvider.signInWithPhone(phoneNumber);
      UserModel? user = authProvider.currentUser;

      if (loginSuccess && user != null && user.userType == AppConstants.userTypePatient) {
        // Usuário já existe e é paciente - login direto
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
          );
        }
        return;
      }

      // Se chegou aqui, é primeiro acesso - precisa do código de vínculo
      if (linkCode == null || linkCode.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Primeiro acesso? Digite o código de vínculo fornecido pelo cuidador'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      // Validar código de vínculo
      final isValid = await patientProvider.validateLinkCode(linkCode);
      if (!isValid) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Código de vínculo inválido ou expirado'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Buscar paciente pelo código
      final patient = await patientProvider.getPatientByLinkCode(linkCode);
      if (patient == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Paciente não encontrado'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Verificar se o telefone corresponde
      if (patient.phoneNumber != phoneNumber) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Telefone não corresponde ao paciente')),
          );
        }
        return;
      }

      // Criar novo usuário paciente
      final success = await authProvider.createUser(
        phoneNumber: phoneNumber,
        userType: AppConstants.userTypePatient,
        linkedPatientId: patient.id,
      );

      if (success && mounted) {
        await patientProvider.markLinkCodeAsUsed(linkCode);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Erro ao criar conta'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.medication,
                  size: 100,
                  color: Colors.blue,
                ),
                const SizedBox(height: 32),
                const Text(
                  'MediAlerta',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Perfil Paciente',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    labelText: 'Telefone',
                    hintText: '(00) 00000-0000',
                    prefixIcon: const Icon(Icons.phone, size: 28),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Digite seu telefone';
                    }
                    if (value.trim().length < 10) {
                      return 'Número inválido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _linkCodeController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 20, letterSpacing: 4),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: 'Código de Vínculo (Primeiro acesso)',
                    hintText: '000000 (opcional se já tiver conta)',
                    prefixIcon: const Icon(Icons.vpn_key, size: 28),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    helperText: 'Opcional se já tiver conta no app',
                  ),
                  validator: (value) {
                    // Código é opcional - só valida se foi preenchido
                    if (value != null && value.trim().isNotEmpty) {
                      if (value.trim().length != 6) {
                        return 'Código deve ter 6 dígitos';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return SizedBox(
                      height: 60,
                      child: ElevatedButton(
                        onPressed: authProvider.isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: authProvider.isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'ENTRAR',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

