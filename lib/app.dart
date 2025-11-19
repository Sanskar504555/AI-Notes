import 'package:flutter/material.dart';
import 'src/theme/app_theme.dart';
import 'src/screens/note_editor_screen.dart';
import 'src/models/note.dart';
import 'src/auth/auth_gate.dart';
import 'src/screens/ai_chat_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,


      home: const AuthGate(),

      routes: {
        '/ai': (context) => const AIChatScreen(),
        '/editor': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;

          if (args is Note) {

            return NoteEditorScreen(note: args);
          }


          return const NoteEditorScreen();
        },
      },
    );
  }
}