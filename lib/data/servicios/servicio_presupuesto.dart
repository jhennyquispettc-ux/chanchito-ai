import 'package:chanchito_ai/data/servicios/api.dart';
import 'package:chanchito_ai/models/modelo_gasto_fijo.dart';

Map<String, String> crearRangoMes(DateTime fecha) {
  return {
    'anio': '${fecha.year}',
    'mes': '${fecha.month}',
    'dia': '${fecha.day}',
    'diasMes': '${DateTime(fecha.year, fecha.month + 1, 0).day}',
    'desde': '${DateTime(fecha.year, fecha.month, 1).millisecondsSinceEpoch}',
    'hasta':
        '${DateTime(fecha.year, fecha.month + 1, 1).millisecondsSinceEpoch}',
  };
}

class ServicioPresupuesto {
  Future<double?> obtenerPresupuestoVigente(DateTime fecha) async {
    final Map<String, dynamic> datos = await Api.obtener(
      '/presupuesto/vigente',
      {'anio': '${fecha.year}', 'mes': '${fecha.month}'},
    );
    return (datos['monto'] as num?)?.toDouble();
  }

  Future<void> guardarPresupuesto(double monto, DateTime fecha) async {
    await Api.enviar('/presupuesto', {
      'monto': monto,
      'anio': fecha.year,
      'mes': fecha.month,
    });
  }

  Future<List<ModeloGastoFijo>> obtenerGastosFijos(DateTime fecha) async {
    final List<dynamic> datos = await Api.obtener(
      '/gastos-fijos',
      crearRangoMes(fecha),
    );
    return datos.map((fila) => ModeloGastoFijo.fromMap(fila)).toList();
  }

  Future<void> insertarGastoFijo(ModeloGastoFijo gasto) async {
    await Api.enviar('/gastos-fijos', gasto.toMap());
  }

  Future<void> eliminarGastoFijo(ModeloGastoFijo gasto) async {
    await Api.eliminar('/gastos-fijos/${gasto.idGastoFijo}');
  }
}
