import 'package:flutter/material.dart';

import '../core/motion/eres_motion.dart';
import '../core/theme/eres_theme.dart';
import '../features/navigation/presentation/eres_shell.dart';

class EresApp extends StatelessWidget {
  const EresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ERES',
      debugShowCheckedModeBanner: false,
      theme: EresTheme.light,
      darkTheme: EresTheme.dark,
      themeMode: ThemeMode.system,
      themeAnimationDuration: EresMotion.standard,
      themeAnimationCurve: EresMotion.enterCurve,
      home: const EresShell(),
    );
  }
}
