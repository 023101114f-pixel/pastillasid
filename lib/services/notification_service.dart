import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../screens/toma_confirmacion_screen.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instancia = NotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> inicializar() async {
    tz_data.initializeTimeZones();

    final TimezoneInfo timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        abrirPantallaConfirmacion(response.payload);
      },
    );

    final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  Future<void> programarToma({
    required int id,
    required String nombreMedicamento,
    required String dosis,
    required String hora,
  }) async {
    final List<String> partes = hora.split(':');
    final int hour = int.parse(partes[0]);
    final int minute = int.parse(partes[1]);

    final tz.TZDateTime fecha = _proximaFecha(hour, minute);

    final String payload = jsonEncode({
      'nombre': nombreMedicamento,
      'dosis': dosis,
      'hora': hora,
    });

    await _plugin.zonedSchedule(
      id: id,
      title: 'Hora de tomar medicamento',
      body: '$nombreMedicamento - $dosis',
      scheduledDate: fecha,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicamentos_channel',
          'Recordatorios de medicamentos',
          channelDescription: 'Alarmas para recordar la toma de medicamentos',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  void abrirPantallaConfirmacion(String? payload) {
    if (payload == null) return;

    try {
      final data = jsonDecode(payload);

      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => TomaConfirmacionScreen(
            nombreMedicamento: data['nombre'] ?? 'Medicamento',
            dosis: data['dosis'] ?? '',
            hora: data['hora'] ?? '',
          ),
        ),
      );
    } catch (_) {
      return;
    }
  }

  tz.TZDateTime _proximaFecha(int hour, int minute) {
    final tz.TZDateTime ahora = tz.TZDateTime.now(tz.local);

    tz.TZDateTime fecha = tz.TZDateTime(
      tz.local,
      ahora.year,
      ahora.month,
      ahora.day,
      hour,
      minute,
    );

    if (fecha.isBefore(ahora)) {
      fecha = fecha.add(const Duration(days: 1));
    }

    return fecha;
  }
}
