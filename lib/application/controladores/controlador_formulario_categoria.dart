import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorFormularioCategoria extends GetxController {
  final ModeloCategoria? categoria;
  final bool esIngreso;
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();

  late final TextEditingController nombre;
  late final TextEditingController palabras;
  late final RxString icono;
  final RxnString error = RxnString();

  ControladorFormularioCategoria({this.categoria, required this.esIngreso});

  String get titulo {
    final String tipo = esIngreso ? 'ingreso' : 'gasto';
    return categoria == null
        ? 'Nueva categoría de $tipo'
        : 'Editar categoría de $tipo';
  }

  @override
  void onInit() {
    super.onInit();
    nombre = TextEditingController(text: categoria?.nombreCategoria ?? '');
    palabras = TextEditingController(
      text: categoria?.palabrasClave.join(', ') ?? '',
    );
    icono = (categoria?.icono ?? 'otro').obs;
  }

  @override
  void onClose() {
    nombre.dispose();
    palabras.dispose();
    super.onClose();
  }

  void seleccionarIcono(String clave) {
    icono.value = clave;
  }

  List<String> separarPalabras() {
    return palabras.text
        .split(',')
        .map((p) => p.trim().toLowerCase())
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();
  }

  Future<void> guardar() async {
    try {
      final ModeloCategoria datos = ModeloCategoria(
        idCategoria: categoria?.idCategoria,
        nombreCategoria: nombre.text.trim(),
        esIngreso: esIngreso,
        icono: icono.value,
        palabrasClave: separarPalabras(),
      );
      ModeloCategoria resultado = datos;
      if (categoria == null) {
        final int id = await _servicioCategoria.insertarCategoria(datos);
        resultado = ModeloCategoria(
          idCategoria: id,
          nombreCategoria: datos.nombreCategoria,
          esIngreso: datos.esIngreso,
          icono: datos.icono,
          palabrasClave: datos.palabrasClave,
        );
      } else {
        await _servicioCategoria.actualizarCategoria(datos);
      }
      Get.back(result: resultado);
    } catch (e) {
      error.value = obtenerMensajeError(e);
    }
  }
}
