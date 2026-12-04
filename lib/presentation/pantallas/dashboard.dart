import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_dashboard.dart';
import 'package:chanchito_ai/presentation/rutas/rutas.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/graficas/grafica_categorias.dart';
import 'package:chanchito_ai/presentation/widgets/graficas/grafica_linea_tiempo.dart';
import 'package:chanchito_ai/presentation/widgets/menu_lateral.dart';
import 'package:chanchito_ai/presentation/widgets/pareja_caminando.dart';
import 'package:chanchito_ai/presentation/widgets/termometro.dart';

class Dashboard extends GetView<ControladorDashboard> {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chanchito AI'),
        actions: [
          IconButton(
            tooltip: '¿Nos damos este gusto?',
            icon: const Icon(Icons.savings_outlined),
            onPressed: controller.abrirAsesor,
          ),
          IconButton(
            tooltip: 'Manual de uso',
            icon: const Icon(Icons.help_outline),
            onPressed: () => Get.toNamed(Rutas.ayuda),
          ),
        ],
      ),
      drawer: const MenuLateral(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Anotar un gasto hablando',
        onPressed: controller.abrirChanchito,
        child: const Icon(Icons.mic),
      ),
      body: Obx(
        () => controller.cargando.value
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: controller.cargarDatos,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    controller.objetivo.value == null
                        ? crearTarjetaSinMeta(context)
                        : ParejaCaminando(
                            objetivo: controller.objetivo.value!,
                            ahorro: controller.ahorroGlobal.value,
                            participantes: controller.participantes.toList(),
                          ),
                    const SizedBox(height: 12),
                    if (controller.comoVamos.value != null)
                      Termometro(
                        estado: controller.comoVamos.value!,
                        alTocar: controller.escucharComoVamos,
                      ),
                    const SizedBox(height: 16),
                    crearFiltroPeriodo(),
                    const SizedBox(height: 12),
                    crearResumen(),
                    const SizedBox(height: 12),
                    crearTarjetaGrafica(
                      context,
                      'Ingresos, gastos y ahorro de los dos',
                      controller.ingresos.value == 0 &&
                              controller.gastos.value == 0
                          ? null
                          : GraficaLineaTiempo(
                              periodos: controller.claves.toList(),
                              ingresos: controller.serieIngresos.toList(),
                              gastos: controller.serieGastos.toList(),
                              ahorro: controller.serieAhorro.toList(),
                              porDia: controller.porDia,
                            ),
                    ),
                    crearTarjetaGrafica(
                      context,
                      'Gastos por categoría',
                      controller.porCategoria.isEmpty
                          ? null
                          : GraficaCategorias(
                              datos: controller.porCategoria.toList(),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget crearTarjetaSinMeta(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.flag_outlined,
          color: Theme.of(context).colorScheme.secondary,
          size: 36,
        ),
        title: const Text('No tienen una meta activa'),
        subtitle: Text(
          'Ahorro disponible: ${formatearMonto(controller.ahorroGlobal.value)}. '
          'Creen una meta en la pestaña Objetivos.',
        ),
      ),
    );
  }

  Widget crearFiltroPeriodo() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(ControladorDashboard.periodos.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(ControladorDashboard.periodos[i]),
              selected: controller.periodo.value == i,
              onSelected: (_) => controller.seleccionarPeriodo(i),
            ),
          );
        }),
      ),
    );
  }

  Widget crearResumen() {
    final double ahorro = controller.ingresos.value - controller.gastos.value;
    return Row(
      children: [
        crearTarjetaResumen(
          'Ingresos',
          controller.ingresos.value,
          Icons.trending_up,
          Colors.teal.shade600,
        ),
        crearTarjetaResumen(
          'Gastos',
          controller.gastos.value,
          Icons.trending_down,
          Colors.orange.shade700,
        ),
        crearTarjetaResumen(
          'Ahorro',
          ahorro,
          Icons.savings,
          ahorro < 0 ? Colors.red.shade600 : Colors.indigo.shade400,
        ),
      ],
    );
  }

  Widget crearTarjetaResumen(
    String titulo,
    double valor,
    IconData icono,
    Color color,
  ) {
    return Expanded(
      child: Card(
        color: color.withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, color: color),
              const SizedBox(height: 6),
              Text(titulo, style: const TextStyle(fontSize: 12)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: valor),
                duration: const Duration(milliseconds: 800),
                builder: (context, animado, _) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatearMonto(animado),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget crearTarjetaGrafica(
    BuildContext context,
    String titulo,
    Widget? grafica,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            grafica ??
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Sin datos en este periodo')),
                ),
          ],
        ),
      ),
    );
  }
}
