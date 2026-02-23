import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ayah_lock/core/constants/app_theme.dart';
import 'package:ayah_lock/presentation/screens/home_screen.dart';
import 'package:ayah_lock/presentation/screens/onboarding_screen.dart';
import 'package:ayah_lock/presentation/providers/settings_provider.dart';

class AyahLockApp extends ConsumerWidget {
  const AyahLockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'AyahLock',
      debugShowCheckedModeBanner: false,
      theme: AyahLockTheme.lightTheme,
      darkTheme: AyahLockTheme.darkTheme,
      themeMode: settings.themeMode,
      home: settings.isFirstLaunch
          ? const OnboardingScreen()
          : const HomeScreen(),
    );
  }
}
