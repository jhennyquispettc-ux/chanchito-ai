import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/application/controladores/controlador_asesor.dart';
import 'package:chanchito_ai/models/modelo_resultado_asesor.dart';
import 'package:chanchito_ai/presentation/widgets/chanchito_personaje.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';

const Map<String, Color> coloresRecomendacion = {
  'Dale': Color(0xFF2E9E6E),
  'Con cuidado': Color(0xFFD9971E),
  'Mejor espera': Color(0xFFE0703A),
  'No ahora': Color(0xFFD64550),
};

String obtenerAnimo(String etiqueta) {
  switch (etiqueta) {
    case 'Dale':
      return 'dale';
    case 'Con cuidado':
      return 'cuidado';
    case 'Mejor espera':
      return 'espera';
    default:
      return 'no';
  }
}

class Asesor extends GetView<ControladorAsesor> {
  const Asesor({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('¿Nos damos este gusto?')),
      body: Obx(
        () => controller.cargando.value
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  crearTarjetaMes(),
                  const SizedBox(height: 12),
                  crearTarjetaCompra(),
                  const SizedBox(height: 12),
                  if (controller.resultado.value == null)
                    crearAviso()
                  else
                    crearRespuesta(controller.resultado.value!),
                ],
              ),
      ),
    );
  }

  Widget crearTarjetaMes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nuestro mes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Tomado de sus ingresos y gastos de este mes, día ${DateTime.now().day}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            crearCampoNumero(controller.presupuesto, 'Presupuesto del mes'),
            const SizedBox(height: 12),
            crearCampoNumero(controller.gastado, 'Gastado hasta hoy'),
          ],
        ),
      ),
    );
  }

  Widget crearTarjetaCompra() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'El gusto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.descripcion,
              decoration: const InputDecoration(
                labelText: '¿Qué quieren comprar?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            crearCampoNumero(controller.monto, 'Cuánto cuesta'),
            const SizedBox(height: 12),
            Text(
              'Qué tan necesario es, ${controller.necesidad.value.toStringAsFixed(0)} de 10',
            ),
            Slider(
              value: controller.necesidad.value,
              min: 0,
              max: 10,
              divisions: 10,
              label: controller.necesidad.value.toStringAsFixed(0),
              onChanged: controller.cambiarNecesidad,
            ),
          ],
        ),
      ),
    );
  }

  Widget crearCampoNumero(TextEditingController campo, String etiqueta) {
    return TextField(
      controller: campo,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixText: 'Bs ',
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget crearAviso() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SvgPicture.asset('assets/personajes/rosa_sonrie.svg', height: 90),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Escriban cuánto cuesta el gusto y el presupuesto del mes, y el chanchito les responde.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget crearRespuesta(ModeloResultadoAsesor resultado) {
    final Color color =
        coloresRecomendacion[resultado.etiqueta] ?? Colors.blueGrey;
    final String animo = obtenerAnimo(resultado.etiqueta);
    final String gusto = controller.gusto.value;
    return Card(
      color: color.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: controller.participantes
                  .map(
                    (p) => ChanchitoPersonaje(
                      participante: p,
                      cara: animo,
                      alto: 110,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            Text(
              resultado.etiqueta,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            if (gusto.isNotEmpty) Text(gusto, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(resultado.explicacion, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Puntaje ${resultado.z.toStringAsFixed(1)} de 100 · Les quedaría ${formatearMonto(controller.quedaria)} al mes',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: controller.abrirRegistroGasto,
              icon: const Icon(Icons.add),
              label: const Text('Registrar este gasto'),
            ),
          ],
        ),
      ),
    );
  }
}
