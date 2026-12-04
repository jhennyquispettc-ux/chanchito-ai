import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_dashboard.dart';
import 'package:chanchito_ai/application/controladores/controlador_movimientos.dart';
import 'package:chanchito_ai/application/controladores/controlador_objetivos.dart';

import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';

class ControladorMenu extends GetxController {
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final RxInt indice = 0.obs;
  final RxList<ModeloParticipante> participantes = <ModeloParticipante>[].obs;

  @override
  void onInit() {
    super.onInit();
    cargarParticipantes();
  }

  Future<void> cargarParticipantes() async {
    participantes.assignAll(await _servicioParticipante.obtenerParticipantes());
  }

  void seleccionarPantalla(int nuevo) {
    indice.value = nuevo;
    recargarPantalla(nuevo);
  }

  void recargarPantalla(int pantalla) {
    switch (pantalla) {
      case 0:
        Get.find<ControladorDashboard>().cargarDatos();
      case 1:
        Get.find<ControladorMovimientos>(tag: 'ingresos').cargarMovimientos();
      case 2:
        Get.find<ControladorMovimientos>(tag: 'gastos').cargarMovimientos();
      default:
        Get.find<ControladorObjetivos>().cargarObjetivos();
    }
  }

  void recargarTodo() {
    cargarParticipantes();
    recargarPantalla(indice.value);
  }

  Future<void> cerrarSesion() async {
    await _servicioSesion.cerrarSesion();
    Get.offAllNamed(Rutas.login);
  }
}
