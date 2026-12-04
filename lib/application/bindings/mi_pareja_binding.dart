import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_mi_pareja.dart';

class MiParejaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorMiPareja());
  }
}
