import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_asesor.dart';

class AsesorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorAsesor());
  }
}
