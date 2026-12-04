import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

final NumberFormat _formatoNumero = NumberFormat('#,##0.00', 'es');
final DateFormat _formatoFecha = DateFormat('dd/MM/yyyy');
final DateFormat _formatoHora = DateFormat('HH:mm');

String formatearMonto(double monto) {
  return 'Bs ${_formatoNumero.format(monto)}';
}

String formatearFecha(DateTime fecha) {
  return _formatoFecha.format(fecha);
}

String formatearHora(DateTime fecha) {
  return _formatoHora.format(fecha);
}

String formatearCompacto(double valor) {
  if (valor.abs() >= 1000) return '${(valor / 1000).toStringAsFixed(1)}k';
  return valor.toStringAsFixed(0);
}

bool esEtiquetaExacta(double valor, TitleMeta meta) {
  final bool esBorde = valor == meta.min || valor == meta.max;
  return !esBorde || valor % meta.appliedInterval == 0;
}
