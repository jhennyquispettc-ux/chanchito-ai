import 'package:flutter/material.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/selector_color.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class ParejaCaminando extends StatefulWidget {
  final ModeloObjetivo objetivo;
  final double ahorro;
  final List<ModeloParticipante> participantes;

  const ParejaCaminando({
    super.key,
    required this.objetivo,
    required this.ahorro,
    required this.participantes,
  });

  @override
  State<ParejaCaminando> createState() => _ParejaCaminandoState();
}

class _ParejaCaminandoState extends State<ParejaCaminando>
    with TickerProviderStateMixin {
  static const double tamanoPersona = 34;
  static const double anchoMeta = 52;

  late final AnimationController _avance;
  late final AnimationController _pasos;
  late Animation<double> _posicion;

  double get _progreso =>
      (widget.ahorro / widget.objetivo.montoObjetivo).clamp(0, 1).toDouble();

  @override
  void initState() {
    super.initState();
    _avance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _pasos = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    caminarHasta(0, _progreso);
  }

  @override
  void didUpdateWidget(covariant ParejaCaminando anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.ahorro != widget.ahorro ||
        anterior.objetivo.montoObjetivo != widget.objetivo.montoObjetivo) {
      caminarHasta(_posicion.value, _progreso);
    }
  }

  void caminarHasta(double inicio, double fin) {
    _posicion = Tween<double>(
      begin: inicio,
      end: fin,
    ).animate(CurvedAnimation(parent: _avance, curve: Curves.easeInOut));
    if (inicio == fin) {
      _avance.value = 1;
      return;
    }
    _pasos.repeat(reverse: true);
    _avance.forward(from: 0).whenComplete(detenerPasos);
  }

  void detenerPasos() {
    if (!mounted) return;
    _pasos.stop();
    _pasos.value = 0;
  }

  @override
  void dispose() {
    _avance.dispose();
    _pasos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final bool llegaron = _progreso >= 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.objetivo.descripcion,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${(_progreso * 100).toStringAsFixed(0)} %',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: colores.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 96,
              child: LayoutBuilder(
                builder: (context, restricciones) {
                  final double anchoPareja =
                      tamanoPersona * widget.participantes.length;
                  final double recorrido =
                      restricciones.maxWidth - anchoPareja - anchoMeta;
                  return AnimatedBuilder(
                    animation: Listenable.merge([_avance, _pasos]),
                    builder: (context, _) => Stack(
                      children: [
                        Positioned(
                          left: anchoPareja / 2,
                          right: anchoMeta / 2,
                          bottom: 10,
                          height: 6,
                          child: CustomPaint(
                            painter: PintorCamino(
                              progreso: _posicion.value,
                              colorAvance: colores.primary,
                              colorPendiente: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          width: anchoMeta,
                          child: crearMeta(colores, llegaron),
                        ),
                        Positioned(
                          left: _posicion.value * recorrido,
                          bottom: 16,
                          child: crearPareja(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              llegaron
                  ? '¡Llegaron! Completen la meta en Objetivos.'
                  : '${formatearMonto(widget.ahorro)} de ${formatearMonto(widget.objetivo.montoObjetivo)}',
            ),
          ],
        ),
      ),
    );
  }

  Widget crearMeta(ColorScheme colores, bool llegaron) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.flag, color: colores.secondary, size: 28),
        AnimatedScale(
          scale: llegaron ? 1.15 : 1,
          duration: const Duration(milliseconds: 400),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: llegaron
                ? colores.secondary
                : colores.secondaryContainer,
            child: Icon(
              obtenerIcono(widget.objetivo.icono),
              color: llegaron ? Colors.white : colores.secondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget crearPareja() {
    final List<Widget> personas = [];
    for (int i = 0; i < widget.participantes.length; i++) {
      final double fase = i.isEven ? _pasos.value : 1 - _pasos.value;
      personas.add(
        Transform.translate(
          offset: Offset(0, -5 * fase),
          child: Transform.rotate(
            angle: (fase - 0.5) * 0.25,
            child: Icon(
              Icons.directions_walk,
              size: tamanoPersona,
              color: convertirColor(widget.participantes[i].color),
            ),
          ),
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: personas);
  }
}

class PintorCamino extends CustomPainter {
  final double progreso;
  final Color colorAvance;
  final Color colorPendiente;

  PintorCamino({
    required this.progreso,
    required this.colorAvance,
    required this.colorPendiente,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double puntoAvance = size.width * progreso;
    final Paint pendiente = Paint()
      ..color = colorPendiente
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final Paint avance = Paint()
      ..color = colorAvance
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;

    for (double x = puntoAvance; x < size.width; x += 12) {
      final double finGuion = (x + 6).clamp(0, size.width).toDouble();
      canvas.drawLine(Offset(x, y), Offset(finGuion, y), pendiente);
    }
    if (puntoAvance > 0) {
      canvas.drawLine(Offset(0, y), Offset(puntoAvance, y), avance);
    }
  }

  @override
  bool shouldRepaint(covariant PintorCamino anterior) {
    return anterior.progreso != progreso;
  }
}
