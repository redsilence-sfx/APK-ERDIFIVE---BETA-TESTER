import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/config/env_config.dart';
import 'core/providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (EnvConfig.hasSupabase) {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );
  }

  final container = ProviderContainer();
  final reporter = container.read(errorReporterProvider);

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reporter.report(
      code: 'FLUTTER_FRAMEWORK_ERROR',
      message: details.exceptionAsString(),
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.report(
      code: 'FLUTTER_PLATFORM_ERROR',
      message: '$error\n${stack.toString().split('\n').take(6).join('\n')}',
    );
    return true;
  };

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ErdifiveApp(),
    ),
  );
}
