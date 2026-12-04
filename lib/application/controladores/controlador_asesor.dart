import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_estadisticas.dart';
import 'package:chanchito_ai/data/servicios/servicio_ia.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/data/servicios/servicio_voz.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/models/modelo_resultado_asesor.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorAsesor extends GetxController {
  final ServicioEstadisticas _servicioEstadisticas =
      Get.find<ServicioEstadisticas>();
  final ServicioIa _servicioIa = Get.find<ServicioIa>();
  final ServicioVoz _servicioVoz = Get.find<ServicioVoz>();
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final ServicioPresupuesto _servicioPresupuesto =
      Get.find<ServicioPresupuesto>();
  final TextEditingController presupuesto = TextEditingController();
  final TextEditingController gastado = TextEditingController();
  final TextEditingController monto = TextEditingController();
  final TextEditingController descripcion = TextEditingController();

  final RxDouble necesidad = 5.0.obs;
  final RxBool cargando = true.obs;
  final Rxn<ModeloResultadoAsesor> resultado = Rxn<ModeloResultadoAsesor>();
  final RxString gusto = ''.obs;
  final RxList<ModeloParticipante> participantes = <ModeloParticipante>[].obs;

  @override
  void onInit() {
    super.onInit();
    for (final TextEditingController c in [presupuesto, gastado, monto]) {
      c.addListener(calcularResultado);
    }
    descripcion.addListener(() => gusto.value = descripcion.text.trim());
    cargarMes();
  }

  @override
  void onClose() {
    presupuesto.dispose();
    gastado.dispose();
    monto.dispose();
    descripcion.dispose();
    super.onClose();
  }

  Future<void> cargarMes() async {
    final DateTime hoy = DateTime.now();
    final Map<String, double> resumen = await _servicioEstadisticas
        .obtenerResumen(desde: DateTime(hoy.year, hoy.month));
    final double? vigente = await _servicioPresupuesto
        .obtenerPresupuestoVigente(hoy);
    presupuesto.text = (vigente ?? resumen['ingresos']!).toStringAsFixed(0);
    participantes.assignAll(await _servicioParticipante.obtenerParticipantes());
    gastado.text = resumen['gastos']!.toStringAsFixed(0);
    cargando.value = false;
  }

  double leerNumero(TextEditingController c) {
    return double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
  }

  double get quedaria =>
      leerNumero(presupuesto) - leerNumero(gastado) - leerNumero(monto);

  void cambiarNecesidad(double valor) {
    necesidad.value = valor;
    calcularResultado();
  }

  Future<void> calcularResultado() async {
    final double valorPresupuesto = leerNumero(presupuesto);
    final double valorMonto = leerNumero(monto);
    if (valorPresupuesto <= 0 || valorMonto <= 0) {
      resultado.value = null;
      return;
    }
    final DateTime hoy = DateTime.now();
    try {
      final ModeloResultadoAsesor nuevo = await _servicioIa.consultarAsesor({
        'presupuesto': valorPresupuesto,
        'gastado': leerNumero(gastado),
        'monto': valorMonto,
        'necesidad': necesidad.value,
        'dia': hoy.day,
        'diasMes': DateTime(hoy.year, hoy.month + 1, 0).day,
      });
      if (nuevo.etiqueta != resultado.value?.etiqueta) {
        _servicioVoz.hablar(nuevo.explicacion);
      }
      resultado.value = nuevo;
    } catch (e) {
      mostrarError(e);
    }
  }

  void abrirRegistroGasto() {
    Get.toNamed(Rutas.formularioMovimiento, arguments: {'esIngreso': false});
  }
}
