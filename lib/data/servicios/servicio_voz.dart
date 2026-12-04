import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class ServicioVoz {
  final SpeechToText _voz = SpeechToText();
  final FlutterTts _habla = FlutterTts();
  String _idioma = 'es_ES';
  Future<void> _cola = Future.value();

  Future<void> hablar(String texto) {
    _cola = _cola.then((_) => decir(texto));
    return _cola;
  }

  Future<void> decir(String texto) async {
    await _habla.setLanguage('es-ES');
    await _habla.awaitSpeakCompletion(true);
    await _habla
        .speak(texto)
        .timeout(const Duration(seconds: 10), onTimeout: () {});
  }

  Future<bool> inicializar(void Function(String) alCambiarEstado) async {
    final bool disponible = await _voz.initialize(
      onStatus: alCambiarEstado,
      onError: (error) => alCambiarEstado('done'),
    );
    if (disponible) {
      final List<String> idiomas = (await _voz.locales())
          .map((l) => l.localeId)
          .toList();
      if (idiomas.contains('es_BO')) _idioma = 'es_BO';
    }
    return disponible;
  }

  Future<void> escuchar(
    void Function(String frase, double? confianza, bool esFinal) alOir,
  ) async {
    await _voz.listen(
      onResult: (r) => alOir(
        r.recognizedWords,
        r.hasConfidenceRating ? r.confidence : null,
        r.finalResult,
      ),
      listenOptions: SpeechListenOptions(
        localeId: _idioma,
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> detener() async {
    await _voz.stop();
    await _habla.stop();
  }
}
