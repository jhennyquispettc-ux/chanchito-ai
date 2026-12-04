import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_login.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorLogin());
  }
}
