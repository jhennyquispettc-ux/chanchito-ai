import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';

class ServicioMovimiento {
  Future<int> insertarMovimiento(ModeloMovimiento movimiento) async {
    final Map<String, dynamic> datos = await Api.enviar(
      '/movimientos',
      movimiento.toMap(),
    );
    return datos['id'];
  }

  Future<void> actualizarMovimiento(ModeloMovimiento movimiento) async {
    await Api.actualizar(
      '/movimientos/${movimiento.idMovimiento}',
      movimiento.toMap(),
    );
  }

  Future<void> eliminarMovimiento(ModeloMovimiento movimiento) async {
    await Api.eliminar('/movimientos/${movimiento.idMovimiento}');
  }

  Future<List<Map<String, dynamic>>> obtenerMovimientosConDetalle(
    bool esIngreso,
  ) async {
    final List<dynamic> datos = await Api.obtener('/movimientos', {
      'esIngreso': esIngreso ? '1' : '0',
    });
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<double> calcularAhorro() async {
    final Map<String, dynamic> datos = await Api.obtener('/movimientos/ahorro');
    return (datos['ahorro'] as num).toDouble();
  }
}
