import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_categorias.dart';

class CategoriasBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControladorCategorias());
  }
}
