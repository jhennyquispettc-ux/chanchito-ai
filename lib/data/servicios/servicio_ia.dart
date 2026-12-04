import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/models/modelo_resultado_asesor.dart';

class ServicioIa {
  Future<ModeloResultadoAsesor> consultarAsesor(
    Map<String, dynamic> datos,
  ) async {
    return ModeloResultadoAsesor.fromJson(
      await Api.enviar('/ia/asesor', datos),
    );
  }

  Future<ModeloResultadoAsesor> consultarComoVamos(DateTime fecha) async {
    return ModeloResultadoAsesor.fromJson(
      await Api.obtener('/ia/como-vamos', crearRangoMes(fecha)),
    );
  }

  Future<Map<String, dynamic>> interpretarFrase(
    String frase, {
    double? monto,
    String? categoria,
  }) async {
    return await Api.enviar('/ia/interpretar', {
      'frase': frase,
      'monto': monto,
      'categoria': categoria,
    });
  }
}
