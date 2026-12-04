import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chanchito_ai/data/servicios/servicio_categoria.dart';
import 'package:chanchito_ai/data/servicios/servicio_estadisticas.dart';
import 'package:chanchito_ai/data/servicios/servicio_movimiento.dart';
import 'package:chanchito_ai/data/servicios/servicio_ia.dart';
import 'package:chanchito_ai/data/servicios/servicio_participante.dart';
import 'package:chanchito_ai/data/servicios/servicio_presupuesto.dart';
import 'package:chanchito_ai/data/servicios/servicio_sesion.dart';
import 'package:chanchito_ai/data/servicios/servicio_voz.dart';
import 'package:chanchito_ai/models/modelo_categoria.dart';
import 'package:chanchito_ai/models/modelo_interpretacion.dart';
import 'package:chanchito_ai/models/modelo_movimiento.dart';
import 'package:chanchito_ai/models/modelo_participante.dart';
import 'package:chanchito_ai/presentation/widgets/formato.dart';
import 'package:chanchito_ai/presentation/widgets/mensajes.dart';

enum Paso { cuanto, enQue, confirmar }

class ControladorChanchito extends GetxController {
  final ServicioSesion _servicioSesion = Get.find<ServicioSesion>();
  final ServicioParticipante _servicioParticipante =
      Get.find<ServicioParticipante>();
  final ServicioCategoria _servicioCategoria = Get.find<ServicioCategoria>();
  final ServicioEstadisticas _servicioEstadisticas =
      Get.find<ServicioEstadisticas>();
  final ServicioPresupuesto _servicioPresupuesto =
      Get.find<ServicioPresupuesto>();
  final ServicioIa _servicioIa = Get.find<ServicioIa>();
  final ServicioVoz _servicioVoz = Get.find<ServicioVoz>();
  final ServicioMovimiento _servicioMovimiento = Get.find<ServicioMovimiento>();
  bool _hayVoz = false;
  Future<void> _habla = Future.value();
  int intentos = 0;

  final RxList<ModeloCategoria> categorias = <ModeloCategoria>[].obs;
  final Rx<Paso> paso = Paso.cuanto.obs;
  final RxString pregunta = ''.obs;
  final Rxn<ModeloParticipante> yo = Rxn<ModeloParticipante>();
  final RxnDouble monto = RxnDouble();
  final Rxn<ModeloCategoria> categoria = Rxn<ModeloCategoria>();
  final Rxn<ModeloInterpretacion> oido = Rxn<ModeloInterpretacion>();
  final RxnString aviso = RxnString();
  final RxBool escuchando = false.obs;
  final RxString parcial = ''.obs;
  final RxBool preparando = false.obs;
  final RxBool procesando = false.obs;
  final RxString enviado = ''.obs;
  final RxBool guardando = false.obs;
  final RxBool guardado = false.obs;

  final TextEditingController entrada = TextEditingController();
  final TextEditingController descripcion = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    cargarDatos();
  }

  @override
  void onClose() {
    _servicioVoz.detener();
    entrada.dispose();
    descripcion.dispose();
    super.onClose();
  }

  Future<void> cargarDatos() async {
    final int? idYo = await _servicioSesion.leerYo();
    final List<ModeloParticipante> participantes = await _servicioParticipante
        .obtenerParticipantes();
    yo.value = participantes.firstWhere((p) => p.idParticipante == idYo);
    categorias.assignAll(
      await _servicioCategoria.obtenerCategoriasPorTipo(false),
    );
    avanzar();
    _hayVoz = await _servicioVoz.inicializar(cambiarEstado);
    if (Get.arguments == true) escuchar();
  }

  void avanzar() {
    if (monto.value == null) {
      paso.value = Paso.cuanto;
      preguntar(
        intentos == 0
            ? '${yo.value!.nombre}, ¿cuánto gastaste?'
            : 'No te entendí el monto. Dime solo el número, '
                  'por ejemplo: veinticinco.',
      );
    } else if (categoria.value == null) {
      paso.value = Paso.enQue;
      preguntar(
        intentos == 0
            ? 'Anoto ${monto.value!.toStringAsFixed(0)} bolivianos. ¿En qué fue?'
            : '¿En qué fue? Puede ser ${nombrarCategorias()}, o dime otra.',
      );
    } else {
      confirmar();
    }
  }

  String nombrarCategorias() {
    final List<String> nombres = categorias
        .take(3)
        .map((c) => c.nombreCategoria)
        .toList();
    if (nombres.length < 2) return nombres.join();
    return '${nombres.sublist(0, nombres.length - 1).join(', ')} '
        'o ${nombres.last}';
  }

  void preguntar(String texto) {
    pregunta.value = texto;
    _habla = _servicioVoz.hablar(texto);
  }

  void elegirMonto(double elegido) {
    monto.value = elegido;
    avanzar();
  }

  void elegirCategoria(ModeloCategoria elegida) {
    categoria.value = elegida;
    descripcion.text = elegida.nombreCategoria;
    avanzar();
  }

  Future<void> enviarTexto() async {
    final String frase = entrada.text.trim();
    if (frase.isEmpty || procesando.value || guardando.value) return;
    entrada.clear();
    if (!await procesarFrase(frase, null)) entrada.text = frase;
  }

  Future<ModeloInterpretacion> interpretarFrase(
    String frase,
    double? confianza,
  ) async {
    final Map<String, dynamic> datos = await _servicioIa.interpretarFrase(
      frase,
      monto: monto.value,
      categoria: categoria.value?.nombreCategoria,
    );
    return ModeloInterpretacion(
      frase: frase,
      confianza: confianza,
      monto: (datos['monto'] as num?)?.toDouble(),
      categoria: categorias.firstWhereOrNull(
        (c) => c.idCategoria == datos['idCategoria'],
      ),
      resaltados: Map<String, String>.from(datos['resaltados']),
      origen: datos['origen'] ?? 'Reglas',
    );
  }

  Future<bool> procesarFrase(String frase, double? confianza) async {
    if (procesando.value) return false;
    procesando.value = true;
    enviado.value = frase;
    try {
      final bool faltabaMonto = monto.value == null;
      final ModeloInterpretacion resultado = await interpretarFrase(
        frase,
        confianza,
      );
      oido.value = resultado;
      if (resultado.monto != null) monto.value = resultado.monto;
      if (resultado.categoria != null) {
        categoria.value = resultado.categoria;
        descripcion.text = describirGasto(resultado);
      }
      final bool completado = faltabaMonto
          ? resultado.monto != null
          : resultado.categoria != null;
      intentos = completado ? 0 : intentos + 1;
      avanzar();
      return true;
    } catch (e) {
      mostrarError(e);
      return false;
    } finally {
      procesando.value = false;
    }
  }

  String describirGasto(ModeloInterpretacion resultado) {
    final String? palabra = resultado.resaltados.entries
        .toList()
        .firstWhereOrNull((entrada) => entrada.value == 'categoria')
        ?.key;
    return palabra?.capitalizeFirst ?? resultado.categoria!.nombreCategoria;
  }

  Future<void> confirmar() async {
    paso.value = Paso.confirmar;
    preguntar(
      '¿Anoto ${monto.value!.toStringAsFixed(0)} bolivianos en '
      '${categoria.value!.nombreCategoria}?',
    );
    aviso.value = await calcularAviso();
    if (aviso.value != null) _habla = _servicioVoz.hablar(aviso.value!);
  }

  Future<String?> calcularAviso() async {
    final DateTime hoy = DateTime.now();
    final Map<String, double> mes = await _servicioEstadisticas.obtenerResumen(
      desde: DateTime(hoy.year, hoy.month),
    );
    final double limite =
        await _servicioPresupuesto.obtenerPresupuestoVigente(hoy) ??
        mes['ingresos']!;
    final double total = mes['gastos']! + monto.value!;
    if (limite <= 0 || total <= limite) return null;
    return '¡Ojo! Con este gasto se pasan del presupuesto del mes por '
        '${formatearMonto(total - limite)}.';
  }

  Future<void> escuchar() async {
    if (!_hayVoz) return mostrarMensaje('No hay reconocimiento de voz.');
    if (escuchando.value) return _servicioVoz.detener();
    if (preparando.value || procesando.value || guardando.value) return;
    preparando.value = true;
    await _habla;
    parcial.value = '';
    escuchando.value = true;
    preparando.value = false;
    await _servicioVoz.escuchar(oir);
  }

  Future<void> oir(String frase, double? confianza, bool esFinal) async {
    parcial.value = frase;
    if (!esFinal || frase.isEmpty) return;
    await procesarFrase(frase, confianza);
    if (paso.value != Paso.confirmar) escuchar();
  }

  void cambiarEstado(String estado) {
    escuchando.value = estado == 'listening';
  }

  void corregir() {
    intentos = 0;
    monto.value = null;
    categoria.value = null;
    oido.value = null;
    aviso.value = null;
    avanzar();
  }

  Future<void> guardar() async {
    if (guardando.value) return;
    guardando.value = true;
    try {
      await _servicioMovimiento.insertarMovimiento(
        ModeloMovimiento(
          idParticipante: yo.value!.idParticipante!,
          idCategoria: categoria.value!.idCategoria!,
          esIngreso: false,
          monto: monto.value!,
          descripcion: descripcion.text,
          fecha: DateTime.now(),
        ),
      );
      guardado.value = true;
      await _servicioVoz.hablar('¡Anotado, ${yo.value!.nombre}!');
      Get.back(result: true);
      mostrarMensaje('¡Anotado, ${yo.value!.nombre}!');
    } catch (e) {
      mostrarError(e);
      guardando.value = false;
    }
  }
}
