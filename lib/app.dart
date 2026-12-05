import 'package:flutter/material.dart';

import 'components/global_values.dart';
import 'components/theme_app.dart';
import 'models/study_topic.dart';
import 'screens/assistant_screen.dart';
import 'screens/home_screen.dart';
import 'services/ai_service.dart';

class AeroMentorApp extends StatelessWidget {
  final AiService aiService;

  const AeroMentorApp({super.key, required this.aiService});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: GlobalValues.themeMode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'AeroMentor',
          debugShowCheckedModeBanner: false,
          theme: ThemeApp.getTheme(Brightness.light),
          darkTheme: ThemeApp.getTheme(Brightness.dark),
          themeMode: themeMode,
          home: const HomeScreen(),
          routes: {
            '/assistant': (context) {
              final args = ModalRoute.of(context)?.settings.arguments;

              return AssistantScreen(
                topic: args is StudyTopic ? args : StudyTopics.general,
                aiService: aiService,
              );
            },
          },
        );
      },
    );
  }
}
