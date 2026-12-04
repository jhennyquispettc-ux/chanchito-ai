import 'package:flutter/material.dart';
import 'package:get/get.dart';

String obtenerMensajeError(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}

void mostrarError(Object error) {
  Get.snackbar(
    'Ups',
    obtenerMensajeError(error),
    backgroundColor: Colors.red.shade700,
    colorText: Colors.white,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
  );
}

void mostrarMensaje(String mensaje) {
  Get.snackbar(
    'Chanchito',
    mensaje,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
  );
}

Future<bool> confirmarEliminacion(
  String titulo,
  String mensaje, [
  String accion = 'Eliminar',
]) async {
  final bool? confirmado = await Get.dialog<bool>(
    AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
          onPressed: () => Get.back(result: true),
          child: Text(accion),
        ),
      ],
    ),
  );
  return confirmado == true;
}

Future<T?> abrirDialogo<T, C extends GetxController>(
  C controlador,
  Widget dialogo,
) async {
  Get.put<C>(controlador);
  final T? resultado = await Get.dialog<T>(dialogo);
  await Future.delayed(const Duration(milliseconds: 400));
  Get.delete<C>();
  return resultado;
}
