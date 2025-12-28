import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'data/services/notification_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/patient_provider.dart';
import 'presentation/providers/medicine_provider.dart';
import 'presentation/providers/medication_record_provider.dart';
import 'presentation/screens/caregiver/caregiver_login_screen.dart';
import 'presentation/screens/patient/patient_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase (opcional - só funciona se configurado)
  // NOTA: Para usar Firebase, você precisa:
  // 1. Criar projeto no Firebase Console
  // 2. Adicionar google-services.json em android/app/
  // 3. Adicionar GoogleService-Info.plist em ios/Runner/
  // 4. Descomentar o plugin do Google Services em android/app/build.gradle.kts
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase inicializado com sucesso');
  } catch (e) {
    debugPrint('Firebase não configurado: $e');
    debugPrint('O app funcionará, mas sem sincronização em tempo real');
    debugPrint('Para habilitar Firebase, siga as instruções no README.md');
  }

  // Inicializar serviço de notificações
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(const MediAlertaApp());
}

class MediAlertaApp extends StatelessWidget {
  const MediAlertaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
        ChangeNotifierProvider(create: (_) => MedicationRecordProvider()),
      ],
      child: MaterialApp(
        title: 'MediAlerta',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const LoginSelectorScreen(),
        routes: {'/login': (context) => const LoginSelectorScreen()},
      ),
    );
  }
}

class LoginSelectorScreen extends StatelessWidget {
  const LoginSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.medication, size: 120, color: Colors.blue),
              const SizedBox(height: 32),
              const Text(
                'MediAlerta',
                style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Lembrete de Medicamentos',
                style: TextStyle(fontSize: 18, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 64),
              SizedBox(
                height: 70,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CaregiverLoginScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.medical_services, size: 32),
                  label: const Text(
                    'CUIDADOR / MÉDICO',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 70,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PatientLoginScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person, size: 32),
                  label: const Text(
                    'PACIENTE',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
