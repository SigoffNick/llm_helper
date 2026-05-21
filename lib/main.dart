import 'package:flutter/material.dart';

import 'debug_vars_reader_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JSON Debug Viewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1E1F22),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4E94CE),
          surface: Color(0xFF2B2B2B),
        ),
        useMaterial3: true,
      ),
      home: const JsonDebuggerDemoScreen(),
    );
  }
}

class JsonDebuggerDemoScreen extends StatelessWidget {
  const JsonDebuggerDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Android Studio JSON Viewer'),
        backgroundColor: const Color(0xFF2B2B2B),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: DebugVarsReaderWidget(
          jsonData: _sampleJson,
          initiallyExpanded: true,
          typesShown: true,
        ),
      ),
    );
  }
}

const Map<String, dynamic> _sampleJson = <String, dynamic>{
  'user': <String, dynamic>{
    'id': 42,
    'name': 'Nick Sigov',
    'isAdmin': true,
    'rating': 4.9,
    'profile': <String, dynamic>{
      'language': 'ru',
      'lastLogin': '2026-05-21T09:40:55.432Z',
      'tags': <String>['flutter', 'debug', 'json'],
    },
  },
  'stats': <String, dynamic>{
    'projects': 12,
    'followers': 1480,
    'online': false,
  },
  'recentCommits': <Map<String, dynamic>>[
    <String, dynamic>{
      'sha': 'a1b2c3d',
      'message': 'Improve JSON variable viewer styling',
    },
    <String, dynamic>{
      'sha': 'd4e5f6g',
      'message': 'Add expand/collapse controls',
    },
  ],
  'nullableField': null,
};
