import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_formulario_participante.dart';

import 'package:chanchito_ai/data/servicios/servicio_pareja.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/pantallas/formulario_participante.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorMiPareja extends GetxController {
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final ServicioPareja _servicioPareja = Get.find<ServicioPareja>();
  final TextEditingController codigo = TextEditingController();

  final Rxn<ModeloParticipante> yo = Rxn<ModeloParticipante>();
  final Rxn<ModeloParticipante> pareja = Rxn<ModeloParticipante>();
  final RxnString codigoGenerado = RxnString();
  final Rxn<DateTime> vence = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    cargarPareja();
  }

  @override
  void onClose() {
    codigo.dispose();
    super.onClose();
  }

  Future<void> cargarPareja() async {
    final int? idYo = await _servicioSesion.leerYo();
    final List<ModeloParticipante> participantes = await _servicioParticipante
        .obtenerParticipantes();
    yo.value = participantes.firstWhere((p) => p.idParticipante == idYo);
    pareja.value = participantes.firstWhereOrNull(
      (p) => p.idParticipante != idYo,
    );
  }

  Future<void> editarPerfil() async {
    final bool? guardado =
        await abrirDialogo<bool, ControladorFormularioParticipante>(
          ControladorFormularioParticipante(
            participante: yo.value!,
            coloresOcupados: [if (pareja.value != null) pareja.value!.color],
          ),
          const FormularioParticipante(),
        );
    if (guardado == true) await cargarPareja();
  }

  Future<void> generarCodigo() async {
    try {
      final Map<String, dynamic> datos = await _servicioPareja.generarCodigo();
      codigoGenerado.value = datos['codigo'];
      vence.value = DateTime.fromMillisecondsSinceEpoch(datos['vence']);
    } catch (e) {
      mostrarError(e);
    }
  }

  Future<void> vincular() async {
    try {
      await _servicioPareja.vincular(codigo.text.trim());
      codigo.clear();
      codigoGenerado.value = null;
      await cargarPareja();
      mostrarMensaje('¡Ahora están vinculados con ${pareja.value!.nombre}!');
    } catch (e) {
      mostrarError(e);
    }
  }

  Future<void> desvincular() async {
    final bool confirmado = await confirmarEliminacion(
      'Desvincular',
      '¿Seguro que desea desvincularse de ${pareja.value!.nombre}?',
      'Desvincular',
    );
    if (!confirmado) return;
    try {
      await _servicioPareja.desvincular();
      await cargarPareja();
      mostrarMensaje('Ya no están vinculados.');
    } catch (e) {
      mostrarError(e);
    }
  }
}
