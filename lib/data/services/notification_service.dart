import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';
import 'dart:io';
import '../../domain/models/medicine_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Inicializar timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));

    // Criar canal de notificação para Android (OBRIGATÓRIO para Android 8.0+)
    if (Platform.isAndroid) {
      const androidChannel = AndroidNotificationChannel(
        'medicine_channel',
        'Lembretes de Medicamentos',
        description: 'Notificações de alarme para tomar medicamentos',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
        ledColor: Color.fromARGB(255, 255, 0, 0), // LED vermelho
      );

      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Pode ser usado para navegação quando o usuário toca na notificação
  }

  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      // Solicitar permissão de notificações (Android 13+)
      final notificationStatus = await Permission.notification.request();
      if (!notificationStatus.isGranted) {
        print('⚠️ Permissão de notificação negada');
        return false;
      }

      // Verificar se notificações estão habilitadas
      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidImplementation != null) {
        final areEnabled = await androidImplementation.areNotificationsEnabled();
        if (areEnabled == false) {
          print('⚠️ Notificações desabilitadas nas configurações');
          return false;
        }
      }

      // Solicitar permissão de alarme exato (Android 12+)
      if (await Permission.scheduleExactAlarm.isDenied) {
        final exactAlarmStatus = await Permission.scheduleExactAlarm.request();
        if (!exactAlarmStatus.isGranted) {
          print('⚠️ Permissão de alarme exato negada - alarmes podem não funcionar');
        }
      }

      // Solicitar ignorar otimização de bateria (importante para alarmes)
      if (await Permission.ignoreBatteryOptimizations.isDenied) {
        final batteryStatus = await Permission.ignoreBatteryOptimizations.request();
        if (!batteryStatus.isGranted) {
          print('⚠️ Otimização de bateria não ignorada - alarmes podem ser bloqueados');
        }
      }

      return true;
    } else if (Platform.isIOS) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  Future<void> scheduleMedicineNotifications(
    MedicineModel medicine,
    String patientId,
  ) async {
    await cancelMedicineNotifications(medicine.id);

    final now = DateTime.now();
    final currentWeekDay = now.weekday - 1; // 0 = Segunda, 6 = Domingo

    print('📅 Agendando notificações para: ${medicine.name}');

    for (final timeStr in medicine.times) {
      final timeParts = timeStr.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      for (final weekDay in medicine.weekDays) {
        // Calcular próxima ocorrência deste dia/horário
        var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
        var daysToAdd = (weekDay - currentWeekDay) % 7;

        // Se é hoje mas o horário já passou, agendar para a próxima semana
        if (daysToAdd == 0) {
          if (scheduledDate.isBefore(now)) {
            daysToAdd = 7; // Próxima semana
          } else {
            // Se é hoje e o horário ainda não passou, agendar para hoje mesmo
            // Mas se for muito próximo (menos de 1 minuto), agendar para amanhã
            final diff = scheduledDate.difference(now);
            if (diff.inSeconds < 60) {
              daysToAdd = 7; // Próxima semana
            }
          }
        }

        scheduledDate = scheduledDate.add(Duration(days: daysToAdd));

        print('⏰ Agendando: ${scheduledDate.toString()} - ${medicine.name}');

        // Agendar notificação
        await _scheduleNotification(
          id: _generateNotificationId(medicine.id, weekDay, hour, minute),
          title: 'Hora do Remédio! 💊',
          body: '${medicine.name} - ${medicine.dosage}',
          scheduledDate: scheduledDate,
          medicineId: medicine.id,
          patientId: patientId,
          repeatInterval: const Duration(days: 7), // Repetir semanalmente
        );
      }
    }

    // Verificar notificações agendadas (debug)
    final pending = await _notifications.pendingNotificationRequests();
    print('✅ Total de notificações agendadas: ${pending.length}');
    for (var notif in pending.take(5)) {
      print('  - ID: ${notif.id}, Título: ${notif.title}');
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String medicineId,
    required String patientId,
    Duration? repeatInterval,
  }) async {
    // Criar payload com informações do remédio
    final payload = 'medicineId:$medicineId|patientId:$patientId';
    
    // Usar som padrão do sistema para alarme
    final androidDetails = AndroidNotificationDetails(
      'medicine_channel', // ID do canal (deve ser o mesmo criado no initialize)
      'Lembretes de Medicamentos',
      channelDescription: 'Notificações de alarme para tomar medicamentos',
      importance: Importance.max, // Máxima importância
      priority: Priority.high, // Alta prioridade
      category: AndroidNotificationCategory.alarm, // Categoria de alarme
      playSound: true, // Tocar som
      enableVibration: true, // Vibrar
      ongoing: false, // Não manter como notificação contínua (permite interação)
      autoCancel: true, // Cancelar quando o usuário interagir
      fullScreenIntent: true, // Abrir em tela cheia quando bloqueado
      channelShowBadge: true,
      // LED configurado no canal, não precisa aqui para evitar erro em Android antigo
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'notification_sound.caf',
      interruptionLevel: InterruptionLevel.critical,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      _convertToTZDateTime(scheduledDate),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: repeatInterval != null
          ? DateTimeComponents.time
          : null,
      payload: payload,
    );
  }

  tz.TZDateTime _convertToTZDateTime(DateTime dateTime) {
    return tz.TZDateTime.from(dateTime, tz.local);
  }

  Future<void> cancelMedicineNotifications(String medicineId) async {
    // Cancelar todas as notificações relacionadas a este remédio
    final pendingNotifications = await _notifications.pendingNotificationRequests();
    
    for (final notification in pendingNotifications) {
      if (notification.payload?.contains('medicineId:$medicineId') ?? false) {
        await _notifications.cancel(notification.id);
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  int _generateNotificationId(String medicineId, int weekDay, int hour, int minute) {
    // Gera um ID único baseado no remédio, dia da semana e horário
    return (medicineId.hashCode + weekDay * 10000 + hour * 100 + minute).abs();
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'medicine_channel',
      'Lembretes de Medicamentos',
      channelDescription: 'Notificações de alarme para tomar medicamentos',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
    );
  }
}

