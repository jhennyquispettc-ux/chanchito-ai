import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:chanchito_ai/data/servicios/servicio_estadisticas.dart';
import 'package:chanchito_ai/data/servicios/servicio_ia.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_notificaciones.dart';
import 'package:chanchito_ai/data/servicios/servicio_objetivo.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/data/servicios/servicio_voz.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/models/modelo_resultado_asesor.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';

class ControladorDashboard extends GetxController {
  static const List<String> periodos = [
    'Este mes',
    '3 meses',
    '6 meses',
    'Este año',
    'Todo',
  ];

  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final ServicioObjetivo _servicioObjetivo = Get.find<ServicioObjetivo>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();
  final ServicioEstadisticas _servicioEstadisticas =
      Get.find<ServicioEstadisticas>();
  final ServicioIa _servicioIa = Get.find<ServicioIa>();
  final ServicioVoz _voz = Get.find<ServicioVoz>();
  final ServicioPresupuesto _servicioPresupuesto =
      Get.find<ServicioPresupuesto>();
  final ServicioNotificaciones _notificaciones =
      Get.find<ServicioNotificaciones>();

  final RxInt periodo = 0.obs;
  final RxBool cargando = true.obs;
  final RxList<ModeloParticipante> participantes = <ModeloParticipante>[].obs;
  final Rxn<ModeloObjetivo> objetivo = Rxn<ModeloObjetivo>();
  final RxDouble ahorroGlobal = 0.0.obs;
  final Rxn<ModeloResultadoAsesor> comoVamos = Rxn<ModeloResultadoAsesor>();
  final RxDouble ingresos = 0.0.obs;
  final RxDouble gastos = 0.0.obs;
  final RxList<String> claves = <String>[].obs;
  final RxList<double> serieIngresos = <double>[].obs;
  final RxList<double> serieGastos = <double>[].obs;
  final RxList<double> serieAhorro = <double>[].obs;
  final RxList<Map<String, dynamic>> porCategoria =
      <Map<String, dynamic>>[].obs;

  bool get porDia => periodo.value == 0;

  @override
  void onInit() {
    super.onInit();
    cargarDatos();
  }

  DateTime? calcularDesde() {
    final DateTime hoy = DateTime.now();
    switch (periodo.value) {
      case 0:
        return DateTime(hoy.year, hoy.month, 1);
      case 1:
        return DateTime(hoy.year, hoy.month - 2, 1);
      case 2:
        return DateTime(hoy.year, hoy.month - 5, 1);
      case 3:
        return DateTime(hoy.year, 1, 1);
      default:
        return null;
    }
  }

  List<String> generarClaves(DateTime inicio) {
    final DateTime hoy = DateTime.now();
    final List<String> lista = [];
    if (porDia) {
      final DateFormat formato = DateFormat('yyyy-MM-dd');
      for (int dia = 1; dia <= hoy.day; dia++) {
        lista.add(formato.format(DateTime(hoy.year, hoy.month, dia)));
      }
      return lista;
    }
    final DateFormat formato = DateFormat('yyyy-MM');
    DateTime mes = DateTime(inicio.year, inicio.month, 1);
    while (!mes.isAfter(hoy)) {
      lista.add(formato.format(mes));
      mes = DateTime(mes.year, mes.month + 1, 1);
    }
    return lista;
  }

  Future<void> cargarDatos() async {
    final DateTime? desde = calcularDesde();
    participantes.assignAll(await _servicioParticipante.obtenerParticipantes());
    objetivo.value = await _servicioObjetivo.obtenerObjetivoActivo();
    ahorroGlobal.value = await _servicioMovimiento.calcularAhorro();
    comoVamos.value = await _servicioIa.consultarComoVamos(DateTime.now());
    avisarPendientes();

    final Map<String, double> resumen = await _servicioEstadisticas
        .obtenerResumen(desde: desde);
    final List<Map<String, dynamic>> porPeriodo = await _servicioEstadisticas
        .obtenerTotalesPorPeriodo(desde: desde, agruparPorDia: porDia);
    porCategoria.assignAll(
      await _servicioEstadisticas.obtenerGastosPorCategoria(desde: desde),
    );
    final DateTime inicio =
        desde ??
        await _servicioEstadisticas.obtenerFechaPrimerMovimiento() ??
        DateTime.now();

    final Map<String, Map<String, dynamic>> filas = {
      for (final fila in porPeriodo) fila['periodo'] as String: fila,
    };
    final List<String> nuevasClaves = generarClaves(inicio);
    final List<double> nuevosIngresos = [];
    final List<double> nuevosGastos = [];
    final List<double> nuevoAhorro = [];
    double acumulado = 0;
    for (final String clave in nuevasClaves) {
      final double ingreso = (filas[clave]?['ingresos'] as num? ?? 0)
          .toDouble();
      final double gasto = (filas[clave]?['gastos'] as num? ?? 0).toDouble();
      acumulado += ingreso - gasto;
      nuevosIngresos.add(ingreso);
      nuevosGastos.add(gasto);
      nuevoAhorro.add(acumulado);
    }

    ingresos.value = resumen['ingresos']!;
    gastos.value = resumen['gastos']!;
    claves.assignAll(nuevasClaves);
    serieIngresos.assignAll(nuevosIngresos);
    serieGastos.assignAll(nuevosGastos);
    serieAhorro.assignAll(nuevoAhorro);
    cargando.value = false;
  }

  void seleccionarPeriodo(int nuevo) {
    periodo.value = nuevo;
    cargarDatos();
  }

  Future<void> avisarPendientes() async {
    final DateTime hoy = DateTime.now();
    await _notificaciones.revisarGastosFijos(
      await _servicioPresupuesto.obtenerGastosFijos(hoy),
    );
    if (comoVamos.value?.etiqueta == '¡Ojo!') {
      await _notificaciones.avisar(
        'ojo-${hoy.month}-${hoy.day}',
        comoVamos.value!.explicacion,
      );
    }
  }

  void escucharComoVamos() {
    _voz.hablar(comoVamos.value!.explicacion);
  }

  Future<void> abrirAsesor() async {
    await Get.toNamed(Rutas.asesor);
    cargarDatos();
  }

  Future<void> abrirChanchito() async {
    await Get.toNamed(Rutas.chanchito, arguments: true);
    cargarDatos();
  }
}
