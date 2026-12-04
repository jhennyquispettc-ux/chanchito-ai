import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_movimiento.dart';

class FormularioMovimientoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorFormularioMovimiento());
  }
}
