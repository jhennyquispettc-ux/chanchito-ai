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
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            crearPregunta(context),
            const SizedBox(height: 16),
            if (controller.escuchando.value)
              Text(
                controller.parcial.value.isEmpty
                    ? 'Te escucho...'
                    : controller.parcial.value,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            if (controller.oido.value != null) crearFraseOida(),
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

  Widget crearPregunta(BuildContext context) {
    final String cara = controller.escuchando.value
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
              onPressed: () => controller.elegirMonto(m),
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
              onPressed: () => controller.elegirCategoria(c),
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
                  onPressed: controller.corregir,
                  child: const Text('Corregir'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: controller.guardar,
                  child: const Text('Guardar'),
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
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.entrada,
                onSubmitted: (_) => controller.enviarTexto(),
                decoration: InputDecoration(
                  hintText: 'Ej: gasté 25 en pollito',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: controller.enviarTexto,
                  ),
                ),
              ),
            ),
            Obx(
              () => AvatarGlow(
                animate: controller.escuchando.value,
                glowColor: Theme.of(context).colorScheme.secondary,
                child: IconButton.filled(
                  iconSize: 32,
                  onPressed: controller.escuchar,
                  icon: Icon(
                    controller.escuchando.value ? Icons.mic : Icons.mic_none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
