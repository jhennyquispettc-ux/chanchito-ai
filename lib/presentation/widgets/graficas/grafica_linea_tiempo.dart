import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:chanchito_ai/presentation/widgets/graficas/leyenda.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';

const List<String> _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

class GraficaLineaTiempo extends StatelessWidget {
  final List<String> periodos;
  final List<double> ingresos;
  final List<double> gastos;
  final List<double> ahorro;
  final bool porDia;

  const GraficaLineaTiempo({
    super.key,
    required this.periodos,
    required this.ingresos,
    required this.gastos,
    required this.ahorro,
    required this.porDia,
  });

  String crearEtiqueta(int indice) {
    final List<String> partes = periodos[indice].split('-');
    if (porDia) return partes[2];
    return _meses[int.parse(partes[1]) - 1];
  }

  List<FlSpot> crearPuntos(List<double> valores) {
    return List.generate(
      valores.length,
      (i) => FlSpot(i.toDouble(), valores[i]),
    );
  }

  LineChartBarData crearLinea(List<double> valores, Color color, bool relleno) {
    return LineChartBarData(
      spots: crearPuntos(valores),
      isCurved: true,
      preventCurveOverShooting: true,
      color: color,
      barWidth: 3,
      dotData: FlDotData(show: valores.length < 15),
      belowBarData: BarAreaData(
        show: relleno,
        color: color.withValues(alpha: 0.12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color colorIngresos = Colors.teal.shade600;
    final Color colorGastos = Colors.orange.shade700;
    final Color colorAhorro = Colors.indigo.shade400;
    final double intervalo = max(1, (periodos.length / 6).ceilToDouble());
    final double minimo = min(
      0,
      [...ingresos, ...gastos, ...ahorro].reduce(min),
    );

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: LineChart(
            duration: const Duration(milliseconds: 600),
            LineChartData(
              minY: minimo,
              lineBarsData: [
                crearLinea(ingresos, colorIngresos, true),
                crearLinea(gastos, colorGastos, true),
                crearLinea(ahorro, colorAhorro, false),
              ],
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: Colors.grey.shade300, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (valor, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        esEtiquetaExacta(valor, meta)
                            ? formatearCompacto(valor)
                            : '',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: intervalo,
                    getTitlesWidget: (valor, meta) {
                      final int indice = valor.toInt();
                      if (indice < 0 || indice >= periodos.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          crearEtiqueta(indice),
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          children: [
            Leyenda(color: colorIngresos, texto: 'Ingresos'),
            Leyenda(color: colorGastos, texto: 'Gastos'),
            Leyenda(color: colorAhorro, texto: 'Ahorro acumulado'),
          ],
        ),
      ],
    );
  }
}
