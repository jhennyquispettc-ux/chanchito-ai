import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_objetivos.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/menu_lateral.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class Objetivos extends GetView<ControladorObjetivos> {
  const Objetivos({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(title: const Text('Objetivos')),
        drawer: const MenuLateral(),
        body: controller.cargando.value
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                children: [
                  crearTitulo(context, 'Meta activa'),
                  controller.activo.value == null
                      ? crearTarjetaSinMeta()
                      : crearTarjetaActiva(context, controller.activo.value!),
                  const SizedBox(height: 24),
                  crearTitulo(context, 'Metas cumplidas'),
                  if (controller.completados.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Todavía no han cumplido ninguna meta',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...controller.completados.map(
                    (fila) => crearTarjetaCompletada(context, fila),
                  ),
                ],
              ),
        floatingActionButton:
            !controller.cargando.value && controller.activo.value == null
            ? FloatingActionButton.extended(
                onPressed: () => controller.abrirFormulario(null),
                icon: const Icon(Icons.add),
                label: const Text('Nueva meta'),
              )
            : null,
      ),
    );
  }

  Widget crearTitulo(BuildContext context, String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget crearTarjetaSinMeta() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.flag_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            const Text(
              'No tienen una meta activa.\nCreen una con el botón "Nueva meta".',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget crearTarjetaActiva(BuildContext context, ModeloObjetivo objetivo) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final double ahorro = controller.ahorro.value;
    final double progreso = (ahorro / objetivo.montoObjetivo).clamp(0, 1);
    final bool alcanzado = progreso >= 1;
    final double faltante = objetivo.montoObjetivo - ahorro;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colores.secondary,
                  child: Icon(
                    obtenerIcono(objetivo.icono),
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        objetivo.descripcion,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('Desde ${formatearFecha(objetivo.fechaInicio)}'),
                      if (objetivo.aporteMensual > 0)
                        Text(
                          'Aporte planificado ${formatearMonto(objetivo.aporteMensual)} al mes',
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (opcion) => opcion == 'editar'
                      ? controller.abrirFormulario(objetivo)
                      : controller.eliminar(objetivo),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatearMonto(ahorro)} de ${formatearMonto(objetivo.montoObjetivo)}',
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(progreso * 100).toStringAsFixed(0)} %',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colores.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progreso),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, valor, _) => LinearProgressIndicator(
                value: valor,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
                color: alcanzado ? colores.secondary : colores.primary,
                backgroundColor: colores.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 16),
            if (!alcanzado)
              Text(
                'Faltan ${formatearMonto(faltante)} para completar la meta',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            if (!alcanzado) const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: alcanzado
                    ? () => controller.completar(objetivo)
                    : null,
                icon: const Icon(Icons.emoji_events),
                label: const Text('Completar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget crearTarjetaCompletada(
    BuildContext context,
    Map<String, dynamic> fila,
  ) {
    final ModeloObjetivo objetivo = ModeloObjetivo.fromMap(fila);
    final double? gastado = (fila['montoGastado'] as num?)?.toDouble();
    final int dias = objetivo.fechaCompletado!
        .difference(objetivo.fechaInicio)
        .inDays;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          child: Icon(obtenerIcono(objetivo.icono)),
        ),
        title: Text(objetivo.descripcion),
        subtitle: Text(
          'Meta ${formatearMonto(objetivo.montoObjetivo)}'
          '${gastado == null ? '' : ' · Gastado ${formatearMonto(gastado)}'}\n'
          'Del ${formatearFecha(objetivo.fechaInicio)} al '
          '${formatearFecha(objetivo.fechaCompletado!)} ($dias días)',
        ),
        isThreeLine: true,
        trailing: Icon(Icons.check_circle, color: Colors.teal.shade600),
      ),
    );
  }
}
