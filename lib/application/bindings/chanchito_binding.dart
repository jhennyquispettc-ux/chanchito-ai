import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_chanchito.dart';

class ChanchitoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorChanchito());
  }
}
