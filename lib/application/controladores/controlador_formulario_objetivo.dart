import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_objetivo.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorFormularioObjetivo extends GetxController {
  final ServicioObjetivo _servicioObjetivo = Get.find<ServicioObjetivo>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController monto = TextEditingController();
  final TextEditingController aporte = TextEditingController();
  final TextEditingController descripcion = TextEditingController();

  ModeloObjetivo? objetivo;
  final RxnString icono = RxnString();
  final RxBool guardando = false.obs;

  @override
  void onInit() {
    super.onInit();
    objetivo = Get.arguments;
    final ModeloObjetivo? actual = objetivo;
    if (actual != null) {
      monto.text = actual.montoObjetivo.toStringAsFixed(2);
      descripcion.text = actual.descripcion;
      if (actual.aporteMensual > 0) {
        aporte.text = actual.aporteMensual.toStringAsFixed(2);
      }
      icono.value = actual.icono;
    }
  }

  @override
  void onClose() {
    monto.dispose();
    aporte.dispose();
    descripcion.dispose();
    super.onClose();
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

  String? validarAporte(String? texto) {
    if (texto == null || texto.trim().isEmpty) return null;
    final double? valor = convertirMonto(texto);
    if (valor == null || valor < 0) return 'Ingrese un aporte válido';
    final double? total = convertirMonto(monto.text);
    if (total != null && valor > total) {
      return 'El aporte no puede ser mayor a la meta';
    }
    return null;
  }

  String? validarDescripcion(String? texto) {
    if (texto == null || texto.trim().isEmpty) return 'Describa la meta';
    return null;
  }

  void seleccionarIcono(String clave) {
    icono.value = clave;
  }

  Future<void> guardar() async {
    if (!formKey.currentState!.validate()) return;
    if (icono.value == null) {
      mostrarError('Elija un icono para la meta.');
      return;
    }
    guardando.value = true;

    final ModeloObjetivo datos = ModeloObjetivo(
      idObjetivo: objetivo?.idObjetivo,
      descripcion: descripcion.text,
      montoObjetivo: convertirMonto(monto.text)!,
      aporteMensual: convertirMonto(aporte.text) ?? 0,
      icono: icono.value!,
      fechaInicio: objetivo?.fechaInicio ?? DateTime.now(),
    );

    try {
      if (objetivo == null) {
        await _servicioObjetivo.insertarObjetivo(datos);
      } else {
        await _servicioObjetivo.actualizarObjetivo(datos);
      }
      Get.back(result: true);
    } catch (e) {
      guardando.value = false;
      mostrarError(e);
    }
  }
}
