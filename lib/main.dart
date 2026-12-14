import 'package:chat_gpt/domain/apis/configuration_repository.dart';
import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';
import 'package:flutter/material.dart' hide State;
import 'package:shared_database/shared_database.dart';

export 'package:chat_gpt/utils/provider.dart';
export 'package:flutter/material.dart' hide State;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SharedDatabase.open();
  await SharedDatabase.ensureCollection('copilot_users');
  await SharedDatabase.ensureCollection('chats');
  await SharedDatabase.ensureCollection('messages');
  await SharedDatabase.ensureCollection('session');

  runApp(const CopilotApp());
}

const _seed = Color(0xFFFACC15);

ThemeData _appTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: brightness,
    surface: isDark ? const Color(0xFF121212) : const Color(0xFFF6F6F4),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    splashFactory: InkSparkle.splashFactory,
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: scheme.surfaceContainerHighest,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? const Color(0x33FFFFFF) : const Color(0x66000000),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? const Color(0x33FFFFFF) : const Color(0x66000000),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _seed, width: 1.2),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: isDark ? const Color(0x1AFFFFFF) : const Color(0x1F000000),
      thickness: 0.5,
      space: 0.5,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurface.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
  );
}

class CopilotApp extends SignalConsumer {
  const CopilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = configurationRepositoryProvider(context)().dark;
    final appRouter = appRouterProvider(context);
    return MaterialApp.router(
      routerDelegate: appRouter.delegate,
      routeInformationParser: appRouter.routeInformationParser,
      backButtonDispatcher: appRouter.backButtonDispatcher,
      debugShowCheckedModeBanner: false,
      theme: _appTheme(Brightness.light),
      darkTheme: _appTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    );
  }
}