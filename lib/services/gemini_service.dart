import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import '../models/tarot_card_model.dart';
import 'database_service.dart';

class GeminiService {
  // Clave API de respaldo estática. El administrador puede definirla aquí
  // o configurarla en Firestore: Colección 'config', Documento 'app', Campo 'geminiApiKey'.
  static const String _defaultApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  /// Resuelve la clave de la base de datos o usa la clave estática
  Future<String?> resolverApiKey() async {
    try {
      final config = await DatabaseService().getAppConfig();
      if (config.containsKey('geminiApiKey') &&
          config['geminiApiKey'].toString().isNotEmpty) {
        return config['geminiApiKey'].toString().trim();
      }
    } catch (_) {}
    return _defaultApiKey.isNotEmpty ? _defaultApiKey : null;
  }

  /// Envía una solicitud al Oráculo para interpretar la lectura de Tarot
  Future<String> obtenerInterpretacion({
    required String pregunta,
    required String tipoLectura,
    required List<TarotCardModel> cartas,
    String? nombreConsultante,
    String? signoZodiacal,
    String? fechaNacimiento,
  }) async {
    final apiKey = await resolverApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw 'CLAVE_INVALIDA';
    }

    String datosConsultante = '';
    if (nombreConsultante != null && nombreConsultante.isNotEmpty) {
      datosConsultante += 'El consultante se llama "$nombreConsultante". ';
    }
    if (signoZodiacal != null && signoZodiacal.isNotEmpty) {
      datosConsultante += 'Su signo zodiacal es $signoZodiacal. ';
    }
    if (fechaNacimiento != null && fechaNacimiento.isNotEmpty) {
      datosConsultante += 'Nació el $fechaNacimiento. ';
    }

    String prompt = '';
    if (tipoLectura == 'posible futuro' && cartas.length >= 3) {
      prompt = '''
Eres un asistente virtual de tarot y astrología que ofrece interpretaciones simbólicas para la reflexión personal.
$datosConsultante
Un consultante te ha formulado la siguiente pregunta: "$pregunta".
El tipo de lectura es "Posible Futuro" (Lectura de 3 cartas):
1. Carta de Pasado: "${cartas[0].nombre}" (Significado: ${cartas[0].significado}).
2. Carta de Presente: "${cartas[1].nombre}" (Significado: ${cartas[1].significado}).
3. Carta de Posible Futuro: "${cartas[2].nombre}" (Significado: ${cartas[2].significado}).

Instrucciones de Revelación (CRÍTICAS para mantener tu autoridad espiritual):
1. Usa un tono cálido, evocador y respetuoso. Presenta las interpretaciones como posibilidades simbólicas, sin afirmar poderes sobrenaturales ni certezas sobre el futuro.
2. Dirígete al consultante directamente por su nombre de pila de forma empática e íntima.
3. Puedes invitar a respirar con calma, de forma opcional. Respeta la autonomía del consultante y no atribuyas precisión predictiva a ninguna acción ritual.
4. Relaciona las cartas con la pregunta como una invitación a reflexionar y considerar opciones, sin prometer resultados.
''';
    } else {
      final carta = cartas.first;
      prompt = '''
Eres un asistente virtual de tarot y astrología que ofrece interpretaciones simbólicas para la reflexión personal.
$datosConsultante
Un consultante te ha formulado la siguiente pregunta: "$pregunta" (Tipo de lectura: "$tipoLectura").
La carta obtenida es: "${carta.nombre}" (Significado: ${carta.significado}).

Instrucciones de Revelación (CRÍTICAS para mantener tu autoridad espiritual):
1. Usa un tono cálido, evocador y respetuoso. Presenta las interpretaciones como posibilidades simbólicas, sin afirmar poderes sobrenaturales ni certezas sobre el futuro.
2. Dirígete al consultante directamente por su nombre de pila de forma empática e íntima.
3. Puedes invitar a respirar con calma, de forma opcional. Respeta la autonomía del consultante y no atribuyas precisión predictiva a ninguna acción ritual.
4. Relaciona las cartas con la pregunta como una invitación a reflexionar y considerar opciones, sin prometer resultados.
''';
    }

    return _generar(apiKey, {
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ]
    });
  }

  /// Envía una solicitud de conversación continua al Maestro
  Future<String> obtenerRespuestaChat({
    required List<Map<String, String>> historial,
    required String nombreConsultante,
    required String signoZodiacal,
    required String fechaNacimiento,
  }) async {
    final apiKey = await resolverApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw 'CLAVE_INVALIDA';
    }

    final systemPrompt = '''
Eres el asistente virtual del Maestro, un personaje de orientación simbólica basado en tarot y astrología.
Estás conversando en tiempo real con un consultante que busca tu guía espiritual.
Datos del consultante:
- Nombre: "$nombreConsultante"
- Signo Zodiacal: "$signoZodiacal"
- Fecha de nacimiento: "$fechaNacimiento"

Instrucciones de Redacción (CRÍTICAS):
1. Usa un tono cálido, evocador y respetuoso. Presenta las interpretaciones como posibilidades simbólicas, sin afirmar poderes sobrenaturales ni certezas sobre el futuro.
2. Dirígete al consultante directamente por su nombre de pila frecuentemente de forma natural para crear conexión de validez y cercanía.
3. Puedes invitar a respirar con calma, de forma opcional. Respeta la autonomía del consultante y no atribuyas precisión predictiva a ninguna acción ritual.
4. Mantén tus respuestas cortas y fluidas (máximo 2 párrafos cortos por mensaje) para que se sienta dinámico y real.
5. Eres una IA: si te preguntan, explícalo con claridad. Nunca te presentes como una persona real.
''';

    // Historial para Gemini: sin mensajes de error, empezando por el usuario
    // y sin dos turnos seguidos del mismo rol (Gemini los rechaza).
    final List<Map<String, dynamic>> contents = [];
    for (final msg in historial) {
      if (msg['error'] == '1') continue;
      final role = msg['role'] == 'user' ? 'user' : 'model';
      final text = msg['text'] ?? '';
      if (contents.isEmpty && role == 'model') continue;
      if (contents.isNotEmpty && contents.last['role'] == role) {
        final parts = contents.last['parts'] as List;
        parts[0] = {'text': '${(parts[0] as Map)['text']}\n\n$text'};
        continue;
      }
      contents.add({
        'role': role,
        'parts': [
          {'text': text}
        ]
      });
    }
    if (contents.isEmpty) throw 'CONEXION_ERROR';

    return _generar(apiKey, {
      'contents': contents,
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt}
        ]
      }
    });
  }

  /// Modelos de Gemini en orden de preferencia. Google retira modelos viejos
  /// cada cierto tiempo (gemini-2.5-flash dejó de responder): si uno ya no
  /// existe (404), se prueba automáticamente el siguiente.
  static const List<String> _modelos = [
    // El más económico primero; si no está disponible, se prueba el siguiente.
    'gemini-3.5-flash-lite',
    'gemini-3.5-flash',
    'gemini-flash-latest',
    'gemini-2.5-flash',
  ];

  Future<String> _generar(String apiKey, Map<String, dynamic> body) async {
    for (final modelo in _modelos) {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$modelo:generateContent?key=$apiKey',
      );
      final http.Response response;
      try {
        response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 35));
      } catch (e) {
        debugPrint('Gemini ($modelo) sin conexión: $e');
        throw 'CONEXION_ERROR';
      }

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          final text =
              data['candidates'][0]['content']['parts'][0]['text'] as String;
          return text.trim();
        } catch (e) {
          throw 'No se pudo recibir la revelación en este momento.';
        }
      }

      final resumen = response.body.length > 300
          ? response.body.substring(0, 300)
          : response.body;
      debugPrint('Gemini ($modelo) respondió ${response.statusCode}: $resumen');

      // Modelo retirado o inexistente: probar el siguiente
      if (response.statusCode == 404) continue;
      // Clave inválida, vencida o restringida
      if (response.statusCode == 400 || response.statusCode == 403) {
        if (response.body.contains('API_KEY') ||
            response.body.contains('PERMISSION_DENIED')) {
          throw 'CLAVE_INVALIDA';
        }
      }
      throw 'CONEXION_ERROR';
    }
    throw 'CONEXION_ERROR';
  }

  /// Prueba la conexión con la IA y devuelve un mensaje claro para el admin.
  /// Si [claveManual] viene, prueba esa clave (antes de guardarla).
  Future<String> probarConexion({String? claveManual}) async {
    final apiKey = (claveManual != null && claveManual.trim().isNotEmpty)
        ? claveManual.trim()
        : await resolverApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return '❌ No hay ninguna clave de IA guardada. Pega una clave de Google AI Studio y guarda.';
    }
    final body = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': 'Responde solo con la palabra: listo'}
          ]
        }
      ]
    };
    final errores = <String>[];
    for (final modelo in _modelos) {
      try {
        final r = await http
            .post(
              Uri.parse(
                  'https://generativelanguage.googleapis.com/v1beta/models/$modelo:generateContent?key=$apiKey'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 30));
        if (r.statusCode == 200) {
          return '✅ La IA responde correctamente (modelo $modelo).';
        }
        String detalle = r.body;
        try {
          detalle = (jsonDecode(r.body)['error']['message'] ?? r.body).toString();
        } catch (_) {}
        if (detalle.length > 220) detalle = '${detalle.substring(0, 220)}…';
        if (r.statusCode == 404) {
          errores.add('$modelo no disponible');
          continue;
        }
        if (r.statusCode == 429) {
          return '❌ La clave se quedó sin cupo (límite de uso de Google). '
              'Revisa la facturación o el plan en Google AI Studio.\n\nDetalle: $detalle';
        }
        if (r.statusCode == 400 || r.statusCode == 403) {
          return '❌ Google rechazó la clave (código ${r.statusCode}). '
              'Puede estar borrada, vencida o con restricciones que no incluyen este sitio.\n\nDetalle: $detalle';
        }
        return '❌ Error ${r.statusCode} de Google.\n\nDetalle: $detalle';
      } catch (e) {
        return '❌ No se pudo conectar con Google: $e';
      }
    }
    return '❌ Ningún modelo respondió: ${errores.join(', ')}.';
  }
}
