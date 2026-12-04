import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_estadisticas.dart';
import 'package:chanchito_ai/data/servicios/servicio_ia.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_notificaciones.dart';
import 'package:chanchito_ai/data/servicios/servicio_objetivo.dart';
import 'package:chanchito_ai/data/servicios/servicio_pareja.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/data/servicios/servicio_voz.dart';

class DependenciasBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ServicioSesion(), permanent: true);
    Get.put(ServicioNotificaciones(), permanent: true);
    Get.lazyPut(() => ServicioParticipante(), fenix: true);
    Get.lazyPut(() => ServicioPareja(), fenix: true);
    Get.lazyPut(() => ServicioCategoria(), fenix: true);
    Get.lazyPut(() => ServicioMovimiento(), fenix: true);
    Get.lazyPut(() => ServicioObjetivo(), fenix: true);
    Get.lazyPut(() => ServicioPresupuesto(), fenix: true);
    Get.lazyPut(() => ServicioEstadisticas(), fenix: true);
    Get.lazyPut(() => ServicioIa(), fenix: true);
    Get.lazyPut(() => ServicioVoz(), fenix: true);
  }
}
