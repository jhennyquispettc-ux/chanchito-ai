import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_reportes.dart';

class ReportesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorReportes());
  }
}
