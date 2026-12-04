import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/models/modelo_objetivo.dart';
import 'package:chanchito_ai/presentation/widgets/selector_icono.dart';

class DialogoCelebracion extends StatefulWidget {
  final ModeloObjetivo objetivo;

  const DialogoCelebracion({super.key, required this.objetivo});

  @override
  State<DialogoCelebracion> createState() => _DialogoCelebracionState();
}

class _DialogoCelebracionState extends State<DialogoCelebracion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _escala;
  late final Animation<double> _giro;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _escala = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _giro = Tween<double>(
      begin: -0.15,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;

    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RotationTransition(
            turns: _giro,
            child: ScaleTransition(
              scale: _escala,
              child: CircleAvatar(
                radius: 48,
                backgroundColor: colores.secondary,
                child: Icon(
                  obtenerIcono(widget.objetivo.icono),
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '¡Meta cumplida!',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: colores.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Lo lograron juntos: ${widget.objetivo.descripcion}',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Get.back(),
          child: const Text('¡Genial!'),
        ),
      ],
    );
  }
}
