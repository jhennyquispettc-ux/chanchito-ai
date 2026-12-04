import 'package:chanchito_ai/data/servicios/api.dart';

class ServicioEstadisticas {
  Map<String, String> crearFiltros({
    DateTime? desde,
    DateTime? hasta,
    bool? esIngreso,
    int? idParticipante,
    List<int> idsCategoria = const [],
  }) {
    return {
      if (desde != null) 'desde': '${desde.millisecondsSinceEpoch}',
      if (hasta != null) 'hasta': '${hasta.millisecondsSinceEpoch}',
      if (esIngreso != null) 'esIngreso': esIngreso ? '1' : '0',
      if (idParticipante != null) 'idParticipante': '$idParticipante',
      if (idsCategoria.isNotEmpty) 'idsCategoria': idsCategoria.join(','),
    };
  }

  Future<DateTime?> obtenerFechaPrimerMovimiento() async {
    final Map<String, dynamic> datos = await Api.obtener(
      '/estadisticas/primera-fecha',
    );
    final int? fecha = datos['fecha'];
    return fecha == null ? null : DateTime.fromMillisecondsSinceEpoch(fecha);
  }

  Future<Map<String, double>> obtenerResumen({
    DateTime? desde,
    int? idParticipante,
  }) async {
    final Map<String, dynamic> datos = await Api.obtener(
      '/estadisticas/resumen',
      crearFiltros(desde: desde, idParticipante: idParticipante),
    );
    return {
      'ingresos': (datos['ingresos'] as num).toDouble(),
      'gastos': (datos['gastos'] as num).toDouble(),
    };
  }

  Future<List<Map<String, dynamic>>> obtenerTotalesPorPeriodo({
    DateTime? desde,
    int? idParticipante,
    required bool agruparPorDia,
  }) async {
    final List<dynamic> datos = await Api.obtener('/estadisticas/periodos', {
      ...crearFiltros(desde: desde, idParticipante: idParticipante),
      'agruparPorDia': agruparPorDia ? '1' : '0',
    });
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<List<Map<String, dynamic>>> obtenerGastosPorCategoria({
    DateTime? desde,
    int? idParticipante,
  }) async {
    final List<dynamic> datos = await Api.obtener(
      '/estadisticas/categorias',
      crearFiltros(desde: desde, idParticipante: idParticipante),
    );
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<List<Map<String, dynamic>>> obtenerMovimientosFiltrados({
    DateTime? desde,
    DateTime? hasta,
    bool? esIngreso,
    int? idParticipante,
    List<int> idsCategoria = const [],
  }) async {
    final List<dynamic> datos = await Api.obtener(
      '/estadisticas/filtrados',
      crearFiltros(
        desde: desde,
        hasta: hasta,
        esIngreso: esIngreso,
        idParticipante: idParticipante,
        idsCategoria: idsCategoria,
      ),
    );
    return List<Map<String, dynamic>>.from(datos);
  }
}
