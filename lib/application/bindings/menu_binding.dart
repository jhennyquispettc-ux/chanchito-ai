import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_dashboard.dart';
import 'package:chanchito_ai/application/controladores/controlador_menu.dart';
import 'package:chanchito_ai/application/controladores/controlador_movimientos.dart';
import 'package:chanchito_ai/application/controladores/controlador_objetivos.dart';

class MenuBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ControladorMenu());
    Get.put(ControladorDashboard());
    Get.put(ControladorMovimientos(esIngreso: true), tag: 'ingresos');
    Get.put(ControladorMovimientos(esIngreso: false), tag: 'gastos');
    Get.put(ControladorObjetivos());
  }
}
