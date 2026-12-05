import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/settings.dart';
import 'theme/app_theme.dart';
import 'ui/watch_library_screen.dart';

class TimegrapherApp extends ConsumerWidget {
  const TimegrapherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      title: 'Timegrapher Log',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      home: const WatchLibraryScreen(),
    );
  }
}
