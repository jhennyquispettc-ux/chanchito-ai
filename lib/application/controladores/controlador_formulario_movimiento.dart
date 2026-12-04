import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_categoria.dart';

import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_objetivo.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/presentation/pantallas/formulario_categoria.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorFormularioMovimiento extends GetxController {
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();
  final ServicioObjetivo _servicioObjetivo = Get.find<ServicioObjetivo>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController monto = TextEditingController();
  final TextEditingController descripcion = TextEditingController();

  late final bool esIngreso;
  ModeloMovimiento? movimiento;
  ModeloObjetivo? objetivoCierre;

  final RxList<ModeloCategoria> categorias = <ModeloCategoria>[].obs;
  final RxnInt idCategoria = RxnInt();
  final Rx<DateTime> fecha = DateTime.now().obs;
  final RxBool cargando = true.obs;
  final RxBool guardando = false.obs;

  String get titulo {
    final String tipo = esIngreso ? 'ingreso' : 'gasto';
    if (objetivoCierre != null) return 'Cumplir objetivo';
    return movimiento == null ? 'Nuevo $tipo' : 'Editar $tipo';
  }

  @override
  void onInit() {
    super.onInit();
    final Map<String, dynamic> argumentos = Get.arguments ?? {};
    esIngreso = argumentos['esIngreso'] ?? false;
    movimiento = argumentos['movimiento'];
    objetivoCierre = argumentos['objetivoCierre'];
    llenarCampos();
    cargarDatos();
  }

  @override
  void onClose() {
    monto.dispose();
    descripcion.dispose();
    super.onClose();
  }

  void llenarCampos() {
    final ModeloMovimiento? actual = movimiento;
    if (actual != null) {
      monto.text = actual.monto.toStringAsFixed(2);
      descripcion.text = actual.descripcion;
      idCategoria.value = actual.idCategoria;
      fecha.value = actual.fecha;
    }
    final ModeloObjetivo? objetivo = objetivoCierre;
    if (objetivo != null) {
      monto.text = objetivo.montoObjetivo.toStringAsFixed(2);
      descripcion.text = objetivo.descripcion;
    }
  }

  Future<void> cargarDatos() async {
    categorias.assignAll(
      await _servicioCategoria.obtenerCategoriasPorTipo(esIngreso),
    );
    cargando.value = false;
  }

  double? convertirMonto(String? texto) {
    if (texto == null) return null;
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  String? validarMonto(String? texto) {
    final double? valor = convertirMonto(texto);
    if (valor == null) return 'Ingrese un monto válido';
    if (valor <= 0) return 'El monto debe ser mayor a 0';
    return null;
  }

  void seleccionarCategoria(int? id) {
    idCategoria.value = id;
  }

  Future<void> seleccionarFecha() async {
    final DateTime? elegida = await showDatePicker(
      context: Get.context!,
      initialDate: fecha.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (elegida != null) fecha.value = elegida;
  }

  Future<void> crearCategoria() async {
    final ModeloCategoria? nueva =
        await abrirDialogo<ModeloCategoria, ControladorFormularioCategoria>(
          ControladorFormularioCategoria(esIngreso: esIngreso),
          const FormularioCategoria(),
        );
    if (nueva == null) return;
    categorias.assignAll(
      await _servicioCategoria.obtenerCategoriasPorTipo(esIngreso),
    );
    idCategoria.value = nueva.idCategoria;
  }

  Future<void> guardar() async {
    if (!formKey.currentState!.validate()) return;
    guardando.value = true;

    final ModeloMovimiento datos = ModeloMovimiento(
      idMovimiento: movimiento?.idMovimiento,
      idParticipante: (await _servicioSesion.leerYo())!,
      idCategoria: idCategoria.value!,
      esIngreso: esIngreso,
      monto: convertirMonto(monto.text)!,
      descripcion: descripcion.text,
      fecha: fecha.value,
      idObjetivo: movimiento?.idObjetivo,
      idGastoFijo: movimiento?.idGastoFijo,
    );

    try {
      if (objetivoCierre != null) {
        await _servicioObjetivo.completarObjetivo(datos);
      } else if (movimiento == null) {
        await _servicioMovimiento.insertarMovimiento(datos);
      } else {
        await _servicioMovimiento.actualizarMovimiento(datos);
      }
      Get.back(result: true);
    } catch (e) {
      guardando.value = false;
      mostrarError(e);
    }
  }
}
