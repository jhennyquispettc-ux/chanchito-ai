import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_objetivo.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/dialogo_celebracion.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorObjetivos extends GetxController {
  final ServicioObjetivo _servicioObjetivo = Get.find<ServicioObjetivo>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();

  final Rxn<ModeloObjetivo> activo = Rxn<ModeloObjetivo>();
  final RxDouble ahorro = 0.0.obs;
  final RxList<Map<String, dynamic>> completados = <Map<String, dynamic>>[].obs;
  final RxBool cargando = true.obs;

  @override
  void onInit() {
    super.onInit();
    cargarObjetivos();
  }

  Future<void> cargarObjetivos() async {
    activo.value = await _servicioObjetivo.obtenerObjetivoActivo();
    ahorro.value = await _servicioMovimiento.calcularAhorro();
    completados.assignAll(await _servicioObjetivo.obtenerCompletadosConGasto());
    cargando.value = false;
  }

  Future<void> abrirFormulario(ModeloObjetivo? objetivo) async {
    final dynamic guardado = await Get.toNamed(
      Rutas.formularioObjetivo,
      arguments: objetivo,
    );
    if (guardado == true) await cargarObjetivos();
  }

  Future<void> eliminar(ModeloObjetivo objetivo) async {
    final bool confirmado = await confirmarEliminacion(
      'Eliminar meta',
      '¿Seguro que desea eliminar "${objetivo.descripcion}"?',
    );
    if (!confirmado) return;
    try {
      await _servicioObjetivo.eliminarObjetivo(objetivo);
      await cargarObjetivos();
      mostrarMensaje('Meta eliminada.');
    } catch (e) {
      mostrarError(e);
    }
  }

  Future<void> completar(ModeloObjetivo objetivo) async {
    final dynamic completado = await Get.toNamed(
      Rutas.formularioMovimiento,
      arguments: {'esIngreso': false, 'objetivoCierre': objetivo},
    );
    if (completado != true) return;
    await cargarObjetivos();
    await Get.dialog(DialogoCelebracion(objetivo: objetivo));
  }
}
