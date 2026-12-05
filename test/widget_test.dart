import 'dart:async';

import 'package:aeromentor/app.dart';
import 'package:aeromentor/models/chat_message.dart';
import 'package:aeromentor/models/study_topic.dart';
import 'package:aeromentor/services/ai_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAiService implements AiService {
  final calls = <List<ChatMessage>>[];
  final topics = <StudyTopic>[];
  bool shouldFail = false;
  Completer<String>? pending;

  @override
  Future<String> answer({
    required StudyTopic topic,
    required List<ChatMessage> messages,
  }) async {
    calls.add(List.of(messages));
    topics.add(topic);

    if (shouldFail) {
      throw const AiServiceException('Error de prueba.');
    }

    if (pending != null) return pending!.future;
    return 'Respuesta de prueba del mentor.';
  }
}

Future<void> openAssistant(WidgetTester tester, FakeAiService service) async {
  await tester.pumpWidget(AeroMentorApp(aiService: service));
  await tester.tap(find.text('Iniciar conversación'));
  await tester.pumpAndSettle();
}

Future<void> sendQuestion(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('questionField')), text);
  await tester.tap(find.byTooltip('Enviar pregunta'));
  await tester.pump();
}

void main() {
  testWidgets('La pantalla principal ofrece temas de estudio', (tester) async {
    await tester.pumpWidget(AeroMentorApp(aiService: FakeAiService()));

    expect(find.text('AeroMentor'), findsOneWidget);
    expect(find.text('Temas de estudio'), findsOneWidget);
    expect(find.text('Aerodinámica'), findsOneWidget);
  });

  testWidgets('No se envían consultas vacías', (tester) async {
    final service = FakeAiService();
    await openAssistant(tester, service);

    await sendQuestion(tester, '   ');
    await tester.pumpAndSettle();

    expect(service.calls, isEmpty);
  });

  testWidgets('Mantiene el contexto de la conversación y el tema', (
    tester,
  ) async {
    final service = FakeAiService();
    await tester.pumpWidget(AeroMentorApp(aiService: service));
    await tester.tap(find.text('Aerodinámica'));
    await tester.pumpAndSettle();

    await sendQuestion(tester, '¿Qué es la sustentación?');
    await tester.pumpAndSettle();

    expect(find.text('Respuesta de prueba del mentor.'), findsOneWidget);
    expect(service.topics.single.title, 'Aerodinámica');

    await sendQuestion(tester, 'Dame un ejemplo.');
    await tester.pumpAndSettle();

    expect(service.calls.length, 2);
    expect(service.calls.last.length, 3);
    expect(service.calls.last.map((message) => message.isUser), [
      true,
      false,
      true,
    ]);
  });

  testWidgets('Bloquea envíos mientras hay una respuesta pendiente', (
    tester,
  ) async {
    final service = FakeAiService()..pending = Completer<String>();
    await openAssistant(tester, service);

    await sendQuestion(tester, '¿Qué es un nudo?');

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.send),
    );
    expect(button.onPressed, isNull);
    expect(service.calls.length, 1);

    service.pending!.complete('Un ejemplo educativo.');
    await tester.pumpAndSettle();

    expect(find.text('Un ejemplo educativo.'), findsOneWidget);
  });

  testWidgets('Permite reintentar una consulta sin duplicar mensajes', (
    tester,
  ) async {
    final service = FakeAiService()..shouldFail = true;
    await openAssistant(tester, service);

    await sendQuestion(tester, '¿Qué es el arrastre?');
    await tester.pumpAndSettle();

    expect(find.text('Error de prueba.'), findsOneWidget);
    service.shouldFail = false;

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(service.calls.length, 2);
    expect(service.calls.last.length, 1);
    expect(find.text('Respuesta de prueba del mentor.'), findsOneWidget);
    expect(find.text('¿Qué es el arrastre?'), findsOneWidget);
  });
}
