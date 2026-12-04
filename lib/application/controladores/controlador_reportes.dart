import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_estadisticas.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/generador_pdf.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

class ControladorReportes extends GetxController {
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();
  final ServicioEstadisticas _servicioEstadisticas =
      Get.find<ServicioEstadisticas>();

  final RxList<ModeloParticipante> participantes = <ModeloParticipante>[].obs;
  final RxList<ModeloCategoria> categorias = <ModeloCategoria>[].obs;
  final Rx<DateTimeRange> rango = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    ),
  ).obs;
  final RxInt tipo = 0.obs;
  final RxnInt idParticipante = RxnInt();
  final RxSet<int> idsCategoria = <int>{}.obs;
  final RxBool generando = false.obs;

  bool? get esIngreso => tipo.value == 0 ? null : tipo.value == 1;

  List<ModeloCategoria> get categoriasVisibles => esIngreso == null
      ? categorias
      : categorias.where((c) => c.esIngreso == esIngreso).toList();

  @override
  void onInit() {
    super.onInit();
    cargarOpciones();
  }

  Future<void> cargarOpciones() async {
    participantes.assignAll(await _servicioParticipante.obtenerParticipantes());
    categorias.assignAll(await _servicioCategoria.obtenerCategorias());
  }

  Future<void> seleccionarRango() async {
    final DateTimeRange? elegido = await showDateRangePicker(
      context: Get.context!,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: rango.value,
    );
    if (elegido != null) rango.value = elegido;
  }

  void seleccionarTipo(int nuevo) {
    tipo.value = nuevo;
    final Set<int> visibles = categoriasVisibles
        .map((c) => c.idCategoria!)
        .toSet();
    idsCategoria.retainWhere(visibles.contains);
  }

  void seleccionarParticipante(int? id) {
    idParticipante.value = id;
  }

  void alternarCategoria(int idCategoria, bool seleccionada) {
    if (seleccionada) {
      idsCategoria.add(idCategoria);
    } else {
      idsCategoria.remove(idCategoria);
    }
  }

  Map<String, String> describirFiltros() {
    final String participante = idParticipante.value == null
        ? 'Todos'
        : participantes
              .firstWhere((p) => p.idParticipante == idParticipante.value)
              .nombre;
    final String nombresCategorias = idsCategoria.isEmpty
        ? 'Todas'
        : categorias
              .where((c) => idsCategoria.contains(c.idCategoria))
              .map((c) => c.nombreCategoria)
              .join(', ');
    return {
      'Fechas':
          '${formatearFecha(rango.value.start)} al ${formatearFecha(rango.value.end)}',
      'Tipo': const [
        'Ingresos y gastos',
        'Solo ingresos',
        'Solo gastos',
      ][tipo.value],
      'Registrado por': participante,
      'Categorías': nombresCategorias,
    };
  }

  Future<Uint8List?> generarPdf() async {
    final List<Map<String, dynamic>> filas = await _servicioEstadisticas
        .obtenerMovimientosFiltrados(
          desde: rango.value.start,
          hasta: rango.value.end.add(const Duration(days: 1)),
          esIngreso: esIngreso,
          idParticipante: idParticipante.value,
          idsCategoria: idsCategoria.toList(),
        );
    if (filas.isEmpty) {
      mostrarMensaje('No hay movimientos con esos filtros.');
      return null;
    }
    return generarReportePdf(filtros: describirFiltros(), filas: filas);
  }

  String crearNombreArchivo() {
    final DateTime hoy = DateTime.now();
    final String fecha =
        '${hoy.year}${hoy.month.toString().padLeft(2, '0')}${hoy.day.toString().padLeft(2, '0')}';
    return 'reporte_chanchito_$fecha.pdf';
  }

  Future<void> descargar({required bool compartir}) async {
    generando.value = true;
    Uint8List? bytes;
    try {
      bytes = await generarPdf();
    } catch (e) {
      mostrarError(e);
    }
    generando.value = false;
    if (bytes == null) return;

    try {
      if (compartir || kIsWeb) {
        await Printing.sharePdf(bytes: bytes, filename: crearNombreArchivo());
        return;
      }
      final String? ruta = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: bytes,
          fileName: crearNombreArchivo(),
          mimeTypesFilter: ['application/pdf'],
        ),
      );
      if (ruta == null) return;
      mostrarMensaje('Reporte guardado correctamente.');
    } catch (e) {
      mostrarError(e);
    }
  }
}
