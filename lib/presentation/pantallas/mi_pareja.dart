import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_mi_pareja.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/widgets/chanchito_personaje.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class MiPareja extends GetView<ControladorMiPareja> {
  const MiPareja({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi pareja')),
      body: Obx(
        () => controller.yo.value == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  crearTarjeta(
                    controller.yo.value!,
                    'Toque para editar',
                    controller.editarPerfil,
                  ),
                  if (controller.pareja.value != null) ...[
                    crearTarjeta(controller.pareja.value!, 'Mi pareja', null),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: controller.desvincular,
                      icon: const Icon(Icons.link_off),
                      label: const Text('Desvincular'),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    crearGenerarCodigo(context),
                    const SizedBox(height: 16),
                    crearIngresarCodigo(),
                  ],
                ],
              ),
      ),
    );
  }

  Widget crearTarjeta(
    ModeloParticipante participante,
    String detalle,
    VoidCallback? tocar,
  ) {
    return Card(
      child: ListTile(
        leading: ChanchitoPersonaje(participante: participante, alto: 56),
        title: Text(
          participante.nombre,
          style: TextStyle(
            color: convertirColor(participante.color),
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(detalle),
        onTap: tocar,
      ),
    );
  }

  Widget crearGenerarCodigo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (controller.codigoGenerado.value != null) ...[
              Text(
                controller.codigoGenerado.value!,
                style: Theme.of(context).textTheme.displayMedium
                    ?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 8),
              ),
              Text('Vence a las ${formatearHora(controller.vence.value!)}'),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed: controller.generarCodigo,
              icon: const Icon(Icons.qr_code),
              label: const Text('Generar código'),
            ),
          ],
        ),
      ),
    );
  }

  Widget crearIngresarCodigo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller.codigo,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Tengo un código',
                border: OutlineInputBorder(),
              ),
            ),
            FilledButton.icon(
              onPressed: controller.vincular,
              icon: const Icon(Icons.link),
              label: const Text('Vincular'),
            ),
          ],
        ),
      ),
    );
  }
}
