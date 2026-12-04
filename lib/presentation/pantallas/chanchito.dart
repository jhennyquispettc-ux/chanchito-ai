import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:highlight_text/highlight_text.dart';
import 'package:chanchito_ai/application/controladores/controlador_chanchito.dart';
import 'package:chanchito_ai/presentation/widgets/chanchito_personaje.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class Chanchito extends GetView<ControladorChanchito> {
  const Chanchito({super.key});

  static const Map<String, Color> coloresResaltado = {
    'monto': Color(0xFFE0668F),
    'categoria': Color(0xFFE65100),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anotar con el chanchito')),
      body: Obx(
        () => controller.yo.value == null
            ? crearCarga()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  crearPregunta(context),
                  const SizedBox(height: 16),
                  if (controller.procesando.value)
                    crearEnvio()
                  else if (controller.escuchando.value)
                    crearEscucha(context)
                  else if (controller.preparando.value)
                    crearPreparando()
                  else if (controller.oido.value != null)
                    crearFraseOida(),
                  const SizedBox(height: 16),
                  switch (controller.paso.value) {
                    Paso.cuanto => crearCuanto(),
                    Paso.enQue => crearEnQue(),
                    Paso.confirmar => crearConfirmacion(context),
                  },
                ],
              ),
      ),
      bottomNavigationBar: crearBarraEntrada(context),
    );
  }

  Widget crearCarga() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Preparando al chanchito...'),
        ],
      ),
    );
  }

  Widget crearEspera({double tamano = 24, Color? color}) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: CircularProgressIndicator(strokeWidth: 3, color: color),
    );
  }

  Widget crearEnvio() {
    return Card(
      child: ListTile(
        title: Text(
          controller.enviado.value,
          style: const TextStyle(fontSize: 18, color: Colors.black87),
        ),
        subtitle: const Text('El chanchito está entendiendo...'),
        trailing: crearEspera(),
      ),
    );
  }

  Widget crearEscucha(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.mic,
          color: Theme.of(context).colorScheme.secondary,
          size: 32,
        ),
        title: Text(
          controller.parcial.value.isEmpty
              ? 'Te escucho...'
              : controller.parcial.value,
          style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
        ),
        subtitle: const Text('Toca el micrófono cuando termines'),
      ),
    );
  }

  Widget crearPreparando() {
    return Card(
      child: ListTile(
        leading: crearEspera(),
        title: const Text('Preparando el micrófono...'),
        subtitle: const Text('Espera que el chanchito termine de hablar'),
      ),
    );
  }

  Widget crearPregunta(BuildContext context) {
    final String cara =
        controller.escuchando.value || controller.procesando.value
        ? 'espera'
        : controller.aviso.value != null
        ? 'cuidado'
        : 'sonrie';
    return Row(
      children: [
        if (controller.yo.value != null)
          ChanchitoPersonaje(participante: controller.yo.value!, cara: cara),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                controller.pregunta.value,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget crearFraseOida() {
    final oido = controller.oido.value!;
    return Card(
      child: ListTile(
        title: TextHighlight(
          text: oido.frase,
          textStyle: const TextStyle(fontSize: 18, color: Colors.black87),
          words: oido.resaltados.map(
            (palabra, tipo) => MapEntry(
              palabra,
              HighlightedWord(
                textStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: coloresResaltado[tipo],
                ),
              ),
            ),
          ),
        ),
        subtitle: Text(
          '${oido.confianza == null ? 'Escrito' : 'Confianza ${(oido.confianza! * 100).toStringAsFixed(0)} %'}'
          ' · Entendido por ${oido.origen}',
        ),
      ),
    );
  }

  Widget crearCuanto() {
    return Wrap(
      spacing: 8,
      children: [10.0, 20.0, 50.0, 100.0, 200.0]
          .map(
            (m) => ActionChip(
              label: Text(formatearMonto(m)),
              onPressed: controller.procesando.value
                  ? null
                  : () => controller.elegirMonto(m),
            ),
          )
          .toList(),
    );
  }

  Widget crearEnQue() {
    return Wrap(
      spacing: 8,
      children: controller.categorias
          .map(
            (c) => ActionChip(
              avatar: Icon(obtenerIconoCategoria(c.icono)),
              label: Text(c.nombreCategoria),
              onPressed: controller.procesando.value
                  ? null
                  : () => controller.elegirCategoria(c),
            ),
          )
          .toList(),
    );
  }

  Widget crearConfirmacion(BuildContext context) {
    final categoria = controller.categoria.value!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(obtenerIconoCategoria(categoria.icono), size: 36),
              title: Text(
                formatearMonto(controller.monto.value!),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              subtitle: Text(
                '${categoria.nombreCategoria} · Registrado por '
                '${controller.yo.value!.nombre}',
              ),
            ),
            TextField(
              controller: controller.descripcion,
              enabled: !controller.guardando.value,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
            if (controller.aviso.value != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  controller.aviso.value!,
                  style: TextStyle(color: Colors.orange.shade900),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: controller.guardando.value
                      ? null
                      : controller.corregir,
                  child: const Text('Corregir'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: controller.guardando.value
                      ? null
                      : controller.guardar,
                  icon: controller.guardado.value
                      ? const Icon(Icons.check_circle)
                      : controller.guardando.value
                      ? crearEspera(tamano: 18)
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    controller.guardado.value
                        ? '¡Anotado!'
                        : controller.guardando.value
                        ? 'Guardando...'
                        : 'Guardar',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget crearBarraEntrada(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          8,
          8 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Obx(() {
          final bool ocupado =
              controller.yo.value == null ||
              controller.procesando.value ||
              controller.guardando.value;
          return Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.entrada,
                  onSubmitted: (_) => controller.enviarTexto(),
                  decoration: InputDecoration(
                    hintText: controller.procesando.value
                        ? 'Enviando...'
                        : 'Ej: gasté 25 en pollito',
                    border: const OutlineInputBorder(),
                    suffixIcon: controller.procesando.value
                        ? Padding(
                            padding: const EdgeInsets.all(12),
                            child: crearEspera(tamano: 20),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: ocupado ? null : controller.enviarTexto,
                          ),
                  ),
                ),
              ),
              AvatarGlow(
                animate: controller.escuchando.value,
                glowColor: Theme.of(context).colorScheme.secondary,
                child: IconButton.filled(
                  iconSize: 32,
                  onPressed: ocupado || controller.preparando.value
                      ? null
                      : controller.escuchar,
                  icon:
                      controller.procesando.value || controller.preparando.value
                      ? crearEspera(tamano: 32)
                      : Icon(
                          controller.escuchando.value
                              ? Icons.mic
                              : Icons.mic_none,
                        ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
