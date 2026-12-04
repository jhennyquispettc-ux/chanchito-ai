import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:chanchito_ai/models/modelo_gasto_fijo.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';

class ServicioNotificaciones {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Set<String> _avisados = {};

  static const NotificationDetails _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      'chanchito',
      'Avisos del chanchito',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> inicializar() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/La_Paz'));
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          web: WebInitializationSettings(),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Sin notificaciones: $e');
    }
  }

  Future<void> avisar(String clave, String mensaje) async {
    if (!_avisados.add(clave)) return;
    try {
      await _plugin.show(
        id: clave.hashCode,
        title: 'Chanchito',
        body: mensaje,
        notificationDetails: _detalles,
      );
    } catch (e) {
      debugPrint('No se pudo avisar: $e');
    }
  }

  Future<void> revisarGastosFijos(List<ModeloGastoFijo> gastos) async {
    final DateTime hoy = DateTime.now();
    for (final ModeloGastoFijo gasto in gastos.where((g) => !g.pagado)) {
      final String detalle =
          '${gasto.descripcion} (${formatearMonto(gasto.monto)})';
      if (gasto.diaPago == hoy.day) {
        await avisar(
          'hoy-${gasto.idGastoFijo}',
          'Hoy toca pagar $detalle. El dinero ya está apartado.',
        );
      } else if (gasto.diaPago == hoy.day + 1) {
        await avisar(
          'manana-${gasto.idGastoFijo}',
          'Mañana toca pagar $detalle. ¡Que no se les pase!',
        );
      }
    }
    if (!kIsWeb) await programar(gastos);
  }

  Future<void> programar(List<ModeloGastoFijo> gastos) async {
    await _plugin.cancelAllPendingNotifications();
    final tz.TZDateTime ahora = tz.TZDateTime.now(tz.local);
    final int diasMes = DateTime(ahora.year, ahora.month + 1, 0).day;
    for (final ModeloGastoFijo gasto in gastos.where((g) => !g.pagado)) {
      final tz.TZDateTime fecha = tz.TZDateTime(
        tz.local,
        ahora.year,
        ahora.month,
        gasto.diaPago > diasMes ? diasMes : gasto.diaPago,
        9,
      );
      if (fecha.isBefore(ahora)) continue;
      await _plugin.zonedSchedule(
        id: gasto.idGastoFijo!,
        title: 'Chanchito',
        body:
            'Hoy toca pagar ${gasto.descripcion} (${formatearMonto(gasto.monto)}). El dinero ya está apartado.',
        scheduledDate: fecha,
        notificationDetails: _detalles,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    final tz.TZDateTime noche = tz.TZDateTime(
      tz.local,
      ahora.year,
      ahora.month,
      ahora.day,
      20,
    );
    await _plugin.zonedSchedule(
      id: 0,
      title: 'Chanchito',
      body: '¿Ya anotaron los gastos de hoy? El chanchito los espera.',
      scheduledDate: noche.isBefore(ahora)
          ? noche.add(const Duration(days: 1))
          : noche,
      notificationDetails: _detalles,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
