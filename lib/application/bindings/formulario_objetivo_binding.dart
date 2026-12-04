import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_objetivo.dart';

class FormularioObjetivoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorFormularioObjetivo());
  }
}
