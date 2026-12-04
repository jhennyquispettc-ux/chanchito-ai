import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';

final List<Color> coloresCategoria = [
  Colors.orange.shade700,
  Colors.teal.shade600,
  Colors.deepPurple.shade400,
  Colors.pink.shade400,
  Colors.amber.shade600,
  Colors.indigo.shade400,
  Colors.green.shade600,
  Colors.brown.shade400,
  Colors.cyan.shade600,
  Colors.red.shade400,
];

class GraficaCategorias extends StatefulWidget {
  final List<Map<String, dynamic>> datos;

  const GraficaCategorias({super.key, required this.datos});

  @override
  State<GraficaCategorias> createState() => _GraficaCategoriasState();
}

class _GraficaCategoriasState extends State<GraficaCategorias> {
  int _tocado = -1;

  double get _total => widget.datos.fold(
    0,
    (suma, fila) => suma + (fila['total'] as num).toDouble(),
  );

  void tocarSeccion(FlTouchEvent evento, PieTouchResponse? respuesta) {
    setState(() {
      if (!evento.isInterestedForInteractions ||
          respuesta?.touchedSection == null) {
        _tocado = -1;
        return;
      }
      _tocado = respuesta!.touchedSection!.touchedSectionIndex;
    });
  }

  Color obtenerColor(int indice) {
    final int idCategoria = widget.datos[indice]['idCategoria'] as int;
    return coloresCategoria[idCategoria % coloresCategoria.length];
  }

  @override
  Widget build(BuildContext context) {
    final double total = _total;

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            duration: const Duration(milliseconds: 400),
            PieChartData(
              centerSpaceRadius: 46,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(touchCallback: tocarSeccion),
              sections: List.generate(widget.datos.length, (i) {
                final double valor = (widget.datos[i]['total'] as num)
                    .toDouble();
                final bool tocado = i == _tocado;
                return PieChartSectionData(
                  value: valor,
                  color: obtenerColor(i),
                  radius: tocado ? 62 : 50,
                  title: valor / total < 0.05 && !tocado
                      ? ''
                      : '${(valor / total * 100).toStringAsFixed(0)}%',
                  titleStyle: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: tocado ? 15 : 11,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(widget.datos.length, (i) {
          final double valor = (widget.datos[i]['total'] as num).toDouble();
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: i == _tocado
                  ? obtenerColor(i).withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 6, backgroundColor: obtenerColor(i)),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.datos[i]['nombreCategoria'])),
                Text(formatearMonto(valor)),
              ],
            ),
          );
        }),
      ],
    );
  }
}
