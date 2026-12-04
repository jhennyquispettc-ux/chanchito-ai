import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';

class ServicioObjetivo {
  Future<ModeloObjetivo?> obtenerObjetivoActivo() async {
    final Map<String, dynamic>? datos = await Api.obtener('/objetivos/activo');
    return datos == null ? null : ModeloObjetivo.fromMap(datos);
  }

  Future<List<Map<String, dynamic>>> obtenerCompletadosConGasto() async {
    final List<dynamic> datos = await Api.obtener('/objetivos/completados');
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<int> insertarObjetivo(ModeloObjetivo objetivo) async {
    final Map<String, dynamic> datos = await Api.enviar(
      '/objetivos',
      objetivo.toMap(),
    );
    return datos['id'];
  }

  Future<void> actualizarObjetivo(ModeloObjetivo objetivo) async {
    await Api.actualizar('/objetivos/${objetivo.idObjetivo}', objetivo.toMap());
  }

  Future<void> eliminarObjetivo(ModeloObjetivo objetivo) async {
    await Api.eliminar('/objetivos/${objetivo.idObjetivo}');
  }

  Future<void> completarObjetivo(ModeloMovimiento gastoCierre) async {
    await Api.enviar('/objetivos/completar', {
      'movimiento': gastoCierre.toMap(),
    });
  }
}
