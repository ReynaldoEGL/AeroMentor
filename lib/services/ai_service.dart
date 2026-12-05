import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/study_topic.dart';

abstract class AiService {
  Future<String> answer({
    required StudyTopic topic,
    required List<ChatMessage> messages,
  });
}

class AiServiceException implements Exception {
  final String message;

  const AiServiceException(this.message);
}

class GeminiAiService implements AiService {
  static const modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  @override
  Future<String> answer({
    required StudyTopic topic,
    required List<ChatMessage> messages,
  }) async {
    if (messages.isEmpty || !messages.last.isUser) {
      throw const AiServiceException('Escribe una pregunta para continuar.');
    }

    final model = FirebaseAI.googleAI().generativeModel(
      model: modelName,
      systemInstruction: Content.system('''
Eres AeroMentor, un tutor educativo de aviación para estudiantes principiantes.
El tema de estudio seleccionado es ${topic.title}.
Responde en español salvo que el usuario solicite practicar otro idioma.
Explica los conceptos con claridad, define las siglas y presenta ejemplos
ficticios cuando sean útiles. Usa texto sencillo y párrafos breves.
Si el tema no es aeronáutico, ayuda al estudiante a relacionarlo con aviación
o sugiere una pregunta pertinente.
En cálculos teóricos, indica unidades, fórmula, pasos y límites; reconoce
cualquier incertidumbre y no presentes resultados como datos certificados.
Nunca sustituyas al instructor, manuales oficiales o autoridades aeronáuticas.
No des instrucciones operativas para un vuelo real, emergencias reales ni
decisiones de despacho o navegación. No inventes fuentes ni condiciones
meteorológicas en tiempo real. Limita tus respuestas a fines de aprendizaje.
'''),
      generationConfig: GenerationConfig(maxOutputTokens: 2048),
    );

    final recentMessages = messages.length > 13
        ? messages.sublist(messages.length - 13)
        : messages;

    final content = recentMessages
        .map(
          (message) => message.isUser
              ? Content.text(message.text)
              : Content.model([TextPart(message.text)]),
        )
        .toList();

    try {
      final response = await model
          .generateContent(content)
          .timeout(const Duration(seconds: 60));

      final text = response.text?.trim();

      if (text == null || text.isEmpty) {
        throw const AiServiceException(
          'No se obtuvo una respuesta. Prueba con una pregunta diferente.',
        );
      }

      return text;
    } on TimeoutException {
      throw const AiServiceException(
        'La respuesta tardó demasiado. Puedes volver a intentarlo.',
      );
    } on AiServiceException {
      rethrow;
    } catch (error) {
      final detail = error.toString().toLowerCase();
      debugPrint('Error de IA: ${error.runtimeType}');

      if (detail.contains('429') || detail.contains('resource_exhausted')) {
        throw const AiServiceException(
          'Se alcanzó un límite de consultas. Espera y vuelve a intentarlo.',
        );
      }

      if (detail.contains('403') ||
          detail.contains('app check') ||
          detail.contains('permission_denied')) {
        throw const AiServiceException(
          'No se pudo autorizar la consulta. Revisa Firebase y App Check.',
        );
      }

      if (detail.contains('404') || detail.contains('not_found')) {
        throw const AiServiceException(
          'El modelo de inteligencia artificial no está disponible.',
        );
      }

      throw const AiServiceException(
        'No fue posible obtener una respuesta. '
        'Revisa tu conexión y vuelve a intentarlo.',
      );
    }
  }
}
