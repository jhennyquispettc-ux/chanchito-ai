import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_presupuesto.dart';

class PresupuestoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorPresupuesto());
  }
}
