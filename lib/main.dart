import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'view/LoginView.dart';

const String _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://gsfrmnvfcwwkplwjwqat.supabase.co',
);
const String _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'sb_publishable_iyGMdVfO0ElUaAdE3o-09A_kogbus08',
);

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    String? startupError;

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
    };

    try {
      await Supabase.initialize(
        url: _supabaseUrl,
        anonKey: _supabaseAnonKey,
      );
    } catch (e, stack) {
      startupError = 'Erro ao iniciar Supabase: $e\n$stack';
    }

    runApp(LoginApp(startupError: startupError));
  }, (error, stack) {
    debugPrint('Uncaught zone error: $error\n$stack');
  });
}

class LoginApp extends StatelessWidget {
  final String? startupError;

  const LoginApp({super.key, this.startupError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fliperama_TI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF2A85),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        ErrorWidget.builder = (FlutterErrorDetails details) {
          return Scaffold(
            backgroundColor: const Color(0xFF0B0718),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    'Erro de interface:\n${details.exceptionAsString()}',
                    style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                ),
              ),
            ),
          );
        };
        return child ?? const SizedBox.shrink();
      },
      home: startupError != null
          ? Scaffold(
              backgroundColor: const Color(0xFF0B0718),
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    startupError!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            )
          : const LoginView(),
    );
  }
}