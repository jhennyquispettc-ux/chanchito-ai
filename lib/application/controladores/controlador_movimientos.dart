import 'package:get/get.dart';

import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorMovimientos extends GetxController {
  final bool esIngreso;
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();

  final RxList<Map<String, dynamic>> movimientos = <Map<String, dynamic>>[].obs;
  final RxBool cargando = true.obs;
  int? idYo;

  ControladorMovimientos({required this.esIngreso});

  @override
  void onInit() {
    super.onInit();
    cargarMovimientos();
  }

  bool esMio(Map<String, dynamic> fila) => fila['idParticipante'] == idYo;

  Future<void> cargarMovimientos() async {
    idYo = await _servicioSesion.leerYo();
    movimientos.assignAll(
      await _servicioMovimiento.obtenerMovimientosConDetalle(esIngreso),
    );
    cargando.value = false;
  }

  Future<void> abrirFormulario(ModeloMovimiento? movimiento) async {
    final dynamic guardado = await Get.toNamed(
      Rutas.formularioMovimiento,
      arguments: {'esIngreso': esIngreso, 'movimiento': movimiento},
    );
    if (guardado == true) await cargarMovimientos();
  }

  Future<bool> eliminar(Map<String, dynamic> fila) async {
    final bool confirmado = await confirmarEliminacion(
      'Eliminar movimiento',
      '¿Eliminar ${formatearMonto((fila['monto'] as num).toDouble())} de ${fila['nombreCategoria']}?',
    );
    if (!confirmado) return false;
    try {
      await _servicioMovimiento.eliminarMovimiento(
        ModeloMovimiento.fromMap(fila),
      );
      mostrarMensaje('Movimiento eliminado.');
      return true;
    } catch (e) {
      mostrarError(e);
      return false;
    }
  }

  void quitarDeLista(Map<String, dynamic> fila) {
    movimientos.remove(fila);
  }
}
