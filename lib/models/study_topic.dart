import 'package:flutter/material.dart';

class StudyTopic {
  final String title;
  final String description;
  final IconData icon;
  final List<String> suggestions;

  const StudyTopic({
    required this.title,
    required this.description,
    required this.icon,
    required this.suggestions,
  });
}

class StudyTopics {
  static const general = StudyTopic(
    title: 'Asistente aeronáutico',
    description: 'Resuelve dudas y explora cualquier tema de aviación.',
    icon: Icons.flight_takeoff,
    suggestions: [
      '¿Cuáles son las cuatro fuerzas del vuelo?',
      '¿Por dónde empezar a estudiar aviación?',
      '¿Qué es un altímetro?',
    ],
  );

  static const all = [
    StudyTopic(
      title: 'Aerodinámica',
      description: 'Sustentación, resistencia y principios del vuelo.',
      icon: Icons.air,
      suggestions: [
        '¿Qué es el ángulo de ataque?',
        '¿Por qué se produce una pérdida de sustentación?',
        'Explica la diferencia entre sustentación y resistencia.',
      ],
    ),
    StudyTopic(
      title: 'Meteorología',
      description: 'Atmósfera, nubes, viento y conceptos meteorológicos.',
      icon: Icons.cloud_outlined,
      suggestions: [
        '¿Qué es un frente frío?',
        '¿Cuál es la diferencia entre METAR y TAF?',
        '¿Qué es la altitud de densidad?',
      ],
    ),
    StudyTopic(
      title: 'Navegación aérea',
      description: 'Rumbo, trayectoria, distancia y tiempo.',
      icon: Icons.explore_outlined,
      suggestions: [
        '¿Cuál es la diferencia entre rumbo y trayectoria?',
        '¿Qué es una milla náutica?',
        'Explícame qué significa velocidad sobre el suelo.',
      ],
    ),
    StudyTopic(
      title: 'Instrumentos de vuelo',
      description: 'Instrumentación y lectura teórica de indicaciones.',
      icon: Icons.speed_outlined,
      suggestions: [
        '¿Qué indica el horizonte artificial?',
        '¿Cómo funciona un altímetro barométrico?',
        '¿Qué diferencias hay entre IAS y TAS?',
      ],
    ),
    StudyTopic(
      title: 'Sistemas de aeronaves',
      description:
          'Motores y sistemas eléctricos, hidráulicos y de combustible.',
      icon: Icons.settings_outlined,
      suggestions: [
        '¿Cómo funciona un motor turbofán?',
        '¿Para qué sirve un sistema hidráulico?',
        '¿Qué diferencia hay entre un motor de pistón y una turbina?',
      ],
    ),
    StudyTopic(
      title: 'Factores humanos',
      description: 'Percepción, fatiga, toma de decisiones y aprendizaje.',
      icon: Icons.psychology_outlined,
      suggestions: [
        '¿Qué significa CRM en aviación?',
        '¿Qué es la conciencia situacional?',
        '¿Por qué importa la fatiga en el estudio aeronáutico?',
      ],
    ),
    StudyTopic(
      title: 'Inglés aeronáutico',
      description:
          'Vocabulario y comunicaciones en un contexto de aprendizaje.',
      icon: Icons.translate,
      suggestions: [
        'Enséñame diez términos de aviación en inglés.',
        '¿Qué significan heading y altitude?',
        'Practiquemos vocabulario de las partes de una aeronave.',
      ],
    ),
    StudyTopic(
      title: 'Matemáticas aeronáuticas',
      description: 'Unidades y ejercicios teóricos de distancia y velocidad.',
      icon: Icons.calculate_outlined,
      suggestions: [
        'Explica la relación entre distancia, velocidad y tiempo.',
        '¿Qué diferencia hay entre un nudo y un km/h?',
        'Propón un ejercicio de conversiones con datos ficticios.',
      ],
    ),
  ];
}
