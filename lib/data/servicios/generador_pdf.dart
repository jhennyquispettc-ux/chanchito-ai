import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:chanchito_ai/presentation/widgets/formato.dart';

const PdfColor _colorTeal = PdfColor.fromInt(0xFF00796B);
const PdfColor _colorNaranja = PdfColor.fromInt(0xFFF57C00);
const PdfColor _colorIndigo = PdfColor.fromInt(0xFF5C6BC0);
const PdfColor _colorRojo = PdfColor.fromInt(0xFFE53935);

Future<Uint8List> generarReportePdf({
  required Map<String, String> filtros,
  required List<Map<String, dynamic>> filas,
}) async {
  double ingresos = 0;
  double gastos = 0;
  for (final Map<String, dynamic> fila in filas) {
    final double monto = (fila['monto'] as num).toDouble();
    if (fila['esIngreso'] == 1) {
      ingresos += monto;
    } else {
      gastos += monto;
    }
  }
  final double saldo = ingresos - gastos;

  final pw.Document documento = pw.Document(title: 'Reporte Chanchito');
  documento.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (contexto) => crearEncabezado(),
      footer: (contexto) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Generado el ${formatearFecha(DateTime.now())} · '
          'Página ${contexto.pageNumber} de ${contexto.pagesCount}',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
        ),
      ),
      build: (contexto) => [
        pw.Text(
          'Filtros aplicados',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
        ),
        pw.SizedBox(height: 6),
        ...filtros.entries.map(
          (filtro) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 2),
            child: pw.RichText(
              text: pw.TextSpan(
                children: [
                  pw.TextSpan(
                    text: '${filtro.key}: ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.TextSpan(text: filtro.value),
                ],
              ),
            ),
          ),
        ),
        pw.SizedBox(height: 16),
        pw.Row(
          children: [
            crearCaja('Ingresos', ingresos, _colorTeal),
            pw.SizedBox(width: 8),
            crearCaja('Gastos', gastos, _colorNaranja),
            pw.SizedBox(width: 8),
            crearCaja('Saldo', saldo, saldo < 0 ? _colorRojo : _colorIndigo),
          ],
        ),
        pw.SizedBox(height: 16),
        crearTabla(filas),
        pw.SizedBox(height: 8),
        pw.Text(
          '${filas.length} movimientos',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return documento.save();
}

pw.Widget crearEncabezado() {
  return pw.Column(
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Chanchito',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: _colorTeal,
            ),
          ),
          pw.Text(
            'Reporte de movimientos',
            style: const pw.TextStyle(fontSize: 14, color: _colorNaranja),
          ),
        ],
      ),
      pw.Divider(color: _colorTeal, thickness: 2),
      pw.SizedBox(height: 8),
    ],
  );
}

pw.Widget crearCaja(String titulo, double valor, PdfColor color) {
  return pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 1.5),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(titulo, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 4),
          pw.Text(
            formatearMonto(valor),
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

pw.Widget crearTabla(List<Map<String, dynamic>> filas) {
  return pw.TableHelper.fromTextArray(
    headers: [
      'Fecha',
      'Tipo',
      'Categoría',
      'Registrado por',
      'Descripción',
      'Monto',
    ],
    data: filas.map((fila) {
      final bool esIngreso = fila['esIngreso'] == 1;
      final double monto = (fila['monto'] as num).toDouble();
      return [
        formatearFecha(DateTime.fromMillisecondsSinceEpoch(fila['fecha'])),
        esIngreso ? 'Ingreso' : 'Gasto',
        fila['nombreCategoria'],
        fila['nombre'],
        fila['descripcion'],
        '${esIngreso ? '+' : '-'} ${formatearMonto(monto)}',
      ];
    }).toList(),
    headerStyle: pw.TextStyle(
      color: PdfColors.white,
      fontWeight: pw.FontWeight.bold,
      fontSize: 10,
    ),
    headerDecoration: const pw.BoxDecoration(color: _colorTeal),
    cellStyle: const pw.TextStyle(fontSize: 9),
    oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
    cellAlignments: {5: pw.Alignment.centerRight},
    columnWidths: {
      0: const pw.FixedColumnWidth(58),
      1: const pw.FixedColumnWidth(46),
      5: const pw.FixedColumnWidth(78),
    },
  );
}
