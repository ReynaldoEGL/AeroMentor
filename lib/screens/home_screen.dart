import 'package:flutter/material.dart';

import '../components/global_values.dart';
import '../models/study_topic.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openTopic(BuildContext context, StudyTopic topic) {
    Navigator.pushNamed(context, '/assistant', arguments: topic);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AeroMentor'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Tema claro' : 'Tema oscuro',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              GlobalValues.themeMode.value = isDark
                  ? ThemeMode.light
                  : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.flight_takeoff,
                    size: 36,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tu bitácora de aprendizaje',
                    style: textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explora los principios de la aviación con un mentor '
                    'inteligente y aprende a tu propio ritmo.',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _openTopic(context, StudyTopics.general),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Iniciar conversación'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Temas de estudio', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Selecciona un tema para orientar al asistente.'),
            const SizedBox(height: 10),
            for (final topic in StudyTopics.all)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                    child: Icon(topic.icon),
                  ),
                  title: Text(
                    topic.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(topic.description),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openTopic(context, topic),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Herramienta de estudio. La IA puede equivocarse; verifica la '
              'información con fuentes oficiales. No usar para vuelos reales.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
