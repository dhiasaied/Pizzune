import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/main_shell.dart';
import 'state/cart_controller.dart';
import 'state/favorites_controller.dart';
import 'state/theme_controller.dart';

class PizzuneApp extends StatelessWidget {
  const PizzuneApp({super.key, required this.prefs, this.cartController});

  final SharedPreferences prefs;

  /// Injectable for tests (e.g. faster order stages).
  final CartController? cartController;

  static const onboardedKey = 'onboarding.done';

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        ChangeNotifierProvider(create: (_) => cartController ?? CartController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          final overlay = theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlay.copyWith(statusBarColor: Colors.transparent),
            child: MaterialApp(
              title: 'Pizzune',
              debugShowCheckedModeBanner: false,
              theme: theme.theme,
              themeAnimationDuration: const Duration(milliseconds: 450),
              themeAnimationCurve: Curves.easeOutCubic,
              home: prefs.getBool(onboardedKey) == true ? const MainShell() : const OnboardingScreen(),
            ),
          );
        },
      ),
    );
  }
}
