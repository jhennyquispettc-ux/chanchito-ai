import 'package:flutter/material.dart';
import 'package:chanchito_ai/models/modelo_resultado_asesor.dart';

class Termometro extends StatelessWidget {
  final ModeloResultadoAsesor estado;
  final VoidCallback alTocar;

  const Termometro({super.key, required this.estado, required this.alTocar});

  Color obtenerColor() {
    if (estado.z < 30) return Colors.red.shade600;
    if (estado.z < 50) return Colors.orange.shade700;
    if (estado.z < 75) return Colors.lightGreen.shade700;
    return Colors.green.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final Color color = obtenerColor();
    return Card(
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('¿Cómo vamos?', style: TextStyle(fontSize: 16)),
                  const Spacer(),
                  Text(
                    estado.etiqueta,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: estado.z / 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, valor, _) => LinearProgressIndicator(
                  value: valor,
                  minHeight: 12,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 10),
              Text(estado.explicacion),
            ],
          ),
        ),
      ),
    );
  }
}
