import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/models/modelo_gasto_fijo.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorPresupuesto extends GetxController {
  final ServicioPresupuesto _servicioPresupuesto =
      Get.find<ServicioPresupuesto>();
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();

  final TextEditingController presupuesto = TextEditingController();
  final TextEditingController descripcion = TextEditingController();
  final TextEditingController monto = TextEditingController();
  final TextEditingController dia = TextEditingController();
  final Rxn<int> idCategoria = Rxn<int>();

  final RxList<ModeloGastoFijo> gastosFijos = <ModeloGastoFijo>[].obs;
  final RxList<ModeloCategoria> categorias = <ModeloCategoria>[].obs;

  double get totalFijos => gastosFijos.fold(0, (suma, g) => suma + g.monto);

  @override
  void onInit() {
    super.onInit();
    cargarDatos();
  }

  @override
  void onClose() {
    presupuesto.dispose();
    descripcion.dispose();
    monto.dispose();
    dia.dispose();
    super.onClose();
  }

  Future<void> cargarDatos() async {
    final double? vigente = await _servicioPresupuesto
        .obtenerPresupuestoVigente(DateTime.now());
    if (vigente != null) presupuesto.text = vigente.toStringAsFixed(2);
    categorias.assignAll(
      await _servicioCategoria.obtenerCategoriasPorTipo(false),
    );
    await cargarGastosFijos();
  }

  Future<void> cargarGastosFijos() async {
    gastosFijos.assignAll(
      await _servicioPresupuesto.obtenerGastosFijos(DateTime.now()),
    );
  }

  Future<void> guardarPresupuesto() async {
    try {
      await _servicioPresupuesto.guardarPresupuesto(
        double.tryParse(presupuesto.text.replaceAll(',', '.')) ?? 0,
        DateTime.now(),
      );
      mostrarMensaje('Presupuesto guardado desde este mes.');
    } catch (e) {
      mostrarError(e);
    }
  }

  void limpiarFormulario() {
    descripcion.clear();
    monto.clear();
    dia.clear();
    idCategoria.value = null;
  }

  Future<void> agregarGastoFijo() async {
    try {
      await _servicioPresupuesto.insertarGastoFijo(
        ModeloGastoFijo(
          descripcion: descripcion.text,
          monto: double.tryParse(monto.text.replaceAll(',', '.')) ?? 0,
          idCategoria: idCategoria.value ?? 0,
          diaPago: int.tryParse(dia.text) ?? 0,
        ),
      );
      Get.back();
      await cargarGastosFijos();
    } catch (e) {
      mostrarError(e);
    }
  }

  Future<void> pagar(ModeloGastoFijo gasto) async {
    try {
      await _servicioMovimiento.insertarMovimiento(
        ModeloMovimiento(
          idParticipante: (await _servicioSesion.leerYo())!,
          idCategoria: gasto.idCategoria,
          esIngreso: false,
          monto: gasto.monto,
          descripcion: gasto.descripcion,
          fecha: DateTime.now(),
          idGastoFijo: gasto.idGastoFijo,
        ),
      );
      await cargarGastosFijos();
      mostrarMensaje('${gasto.descripcion} pagado.');
    } catch (e) {
      mostrarError(e);
    }
  }

  Future<void> eliminar(ModeloGastoFijo gasto) async {
    final bool confirmado = await confirmarEliminacion(
      'Eliminar gasto fijo',
      '¿Seguro que desea eliminar "${gasto.descripcion}"?',
    );
    if (!confirmado) return;
    await _servicioPresupuesto.eliminarGastoFijo(gasto);
    await cargarGastosFijos();
  }
}
