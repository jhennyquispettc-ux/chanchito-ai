import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_movimientos.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/menu_lateral.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class Movimientos extends GetView<ControladorMovimientos> {
  final bool esIngreso;

  const Movimientos({super.key, required this.esIngreso});

  @override
  String? get tag => esIngreso ? 'ingresos' : 'gastos';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(esIngreso ? 'Ingresos' : 'Gastos')),
      drawer: const MenuLateral(),
      body: Obx(
        () => controller.cargando.value
            ? const Center(child: CircularProgressIndicator())
            : controller.movimientos.isEmpty
            ? crearMensajeVacio()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                itemCount: controller.movimientos.length,
                itemBuilder: (context, i) =>
                    crearTarjeta(controller.movimientos[i]),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.abrirFormulario(null),
        icon: const Icon(Icons.add),
        label: Text(esIngreso ? 'Nuevo ingreso' : 'Nuevo gasto'),
      ),
    );
  }

  Widget crearMensajeVacio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            esIngreso ? Icons.savings_outlined : Icons.receipt_long,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            esIngreso
                ? 'Aún no hay ingresos registrados'
                : 'Aún no hay gastos registrados',
          ),
        ],
      ),
    );
  }

  Widget crearTarjeta(Map<String, dynamic> fila) {
    final Color colorParticipante = convertirColor(fila['color']);
    final String descripcion = fila['descripcion'] as String;
    final DateTime fecha = DateTime.fromMillisecondsSinceEpoch(fila['fecha']);
    final double monto = (fila['monto'] as num).toDouble();
    final bool esCierre = fila['idObjetivo'] != null;
    final bool esMio = controller.esMio(fila);

    return Dismissible(
      key: ValueKey(fila['idMovimiento']),
      direction: esMio ? DismissDirection.endToStart : DismissDirection.none,
      confirmDismiss: (_) => controller.eliminar(fila),
      onDismissed: (_) => controller.quitarDeLista(fila),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          onTap: esMio
              ? () => controller.abrirFormulario(ModeloMovimiento.fromMap(fila))
              : null,
          leading: CircleAvatar(
            backgroundColor: colorParticipante.withValues(alpha: 0.15),
            foregroundColor: colorParticipante,
            child: Icon(
              esCierre
                  ? Icons.flag
                  : obtenerIconoCategoria(fila['icono'] ?? 'otro'),
            ),
          ),
          title: Text(
            descripcion.isEmpty ? fila['nombreCategoria'] : descripcion,
          ),
          subtitle: Text(
            esCierre
                ? 'Meta: ${fila['descripcionObjetivo']} · ${formatearFecha(fecha)}'
                : '${fila['nombreCategoria']} · ${formatearFecha(fecha)}\nRegistrado por ${fila['nombre']}',
          ),
          isThreeLine: !esCierre,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!esMio) const Icon(Icons.lock_outline, size: 16),
              const SizedBox(width: 4),
              Text(
                '${esIngreso ? '+' : '-'} ${formatearMonto(monto)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: esIngreso
                      ? Colors.teal.shade700
                      : Colors.orange.shade800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
