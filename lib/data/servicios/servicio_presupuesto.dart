import 'package:chanchito_ai/data/servicios/api.dart';

class ServicioPresupuesto {
  Future<double?> obtenerPresupuestoVigente(DateTime fecha) async {
    final Map<String, dynamic> datos = await Api.obtener(
      '/presupuesto/vigente',
      {'anio': '${fecha.year}', 'mes': '${fecha.month}'},
    );
    return (datos['monto'] as num?)?.toDouble();
  }
}
