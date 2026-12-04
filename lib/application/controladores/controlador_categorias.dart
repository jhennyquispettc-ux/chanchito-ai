import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/presentation/pantallas/formulario_categoria.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorCategorias extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();
  late final TabController tabController;

  final RxList<ModeloCategoria> ingresos = <ModeloCategoria>[].obs;
  final RxList<ModeloCategoria> gastos = <ModeloCategoria>[].obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    cargarCategorias();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  Future<void> cargarCategorias() async {
    ingresos.assignAll(await _servicioCategoria.obtenerCategoriasPorTipo(true));
    gastos.assignAll(await _servicioCategoria.obtenerCategoriasPorTipo(false));
  }

  Future<void> abrirFormulario(
    ModeloCategoria? categoria,
    bool esIngreso,
  ) async {
    final ModeloCategoria? resultado =
        await abrirDialogo<ModeloCategoria, ControladorFormularioCategoria>(
          ControladorFormularioCategoria(
            categoria: categoria,
            esIngreso: esIngreso,
          ),
          const FormularioCategoria(),
        );
    if (resultado != null) await cargarCategorias();
  }

  void agregarEnPestanaActual() {
    abrirFormulario(null, tabController.index == 0);
  }

  Future<void> eliminar(ModeloCategoria categoria) async {
    final bool confirmado = await confirmarEliminacion(
      'Eliminar categoría',
      '¿Seguro que desea eliminar "${categoria.nombreCategoria}"?',
    );
    if (!confirmado) return;
    try {
      await _servicioCategoria.eliminarCategoria(categoria);
      await cargarCategorias();
      mostrarMensaje('Categoría eliminada.');
    } catch (e) {
      mostrarError(e);
    }
  }
}
