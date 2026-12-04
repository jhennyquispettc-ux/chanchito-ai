import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_reportes.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';

class Reportes extends GetView<ControladorReportes> {
  const Reportes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            crearSeccion(
              context,
              'Rango de fechas',
              Card(
                child: ListTile(
                  leading: const Icon(Icons.date_range),
                  title: Text(
                    '${formatearFecha(controller.rango.value.start)}  —  ${formatearFecha(controller.rango.value.end)}',
                  ),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: controller.seleccionarRango,
                ),
              ),
            ),
            crearSeccion(
              context,
              'Tipo de movimiento',
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Todos')),
                  ButtonSegment(
                    value: 1,
                    label: Text('Ingresos'),
                    icon: Icon(Icons.trending_up),
                  ),
                  ButtonSegment(
                    value: 2,
                    label: Text('Gastos'),
                    icon: Icon(Icons.trending_down),
                  ),
                ],
                selected: {controller.tipo.value},
                onSelectionChanged: (seleccion) =>
                    controller.seleccionarTipo(seleccion.first),
              ),
            ),
            crearSeccion(
              context,
              'Registrado por',
              DropdownButtonFormField<int?>(
                initialValue: controller.idParticipante.value,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Todos'),
                  ),
                  ...controller.participantes.map(
                    (p) => DropdownMenuItem<int?>(
                      value: p.idParticipante,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 8,
                            backgroundColor: convertirColor(p.color),
                          ),
                          const SizedBox(width: 8),
                          Text(p.nombre),
                        ],
                      ),
                    ),
                  ),
                ],
                onChanged: controller.seleccionarParticipante,
              ),
            ),
            crearSeccion(
              context,
              'Categorías',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: controller.categoriasVisibles.map((categoria) {
                      return FilterChip(
                        label: Text(categoria.nombreCategoria),
                        selected: controller.idsCategoria.contains(
                          categoria.idCategoria,
                        ),
                        onSelected: (seleccionada) =>
                            controller.alternarCategoria(
                              categoria.idCategoria!,
                              seleccionada,
                            ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.idsCategoria.isEmpty
                        ? 'Sin selección se incluyen todas'
                        : '${controller.idsCategoria.length} seleccionadas',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: controller.generando.value
                  ? null
                  : () => controller.descargar(compartir: false),
              icon: controller.generando.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf),
              label: const Text('Descargar PDF'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: controller.generando.value
                  ? null
                  : () => controller.descargar(compartir: true),
              icon: const Icon(Icons.share),
              label: const Text('Compartir PDF'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget crearSeccion(BuildContext context, String titulo, Widget contenido) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          contenido,
        ],
      ),
    );
  }
}
