import 'package:flutter/material.dart';

/// A named accent preset shown in the Theme Studio.
class AccentPreset {
  const AccentPreset(this.name, this.color);
  final String name;
  final Color color;
}

/// Background "tones" for the dark appearance. Each tone is a family of
/// surfaces that pair well with any accent.
enum SurfaceTone {
  midnight('Midnight', Color(0xFF0B0F1C), Color(0xFF141A2B), Color(0xFF1D2438)),
  espresso('Espresso', Color(0xFF140E0B), Color(0xFF1F1713), Color(0xFF2B211B)),
  graphite('Graphite', Color(0xFF0F1011), Color(0xFF18191B), Color(0xFF232427)),
  forest('Forest', Color(0xFF0A120F), Color(0xFF121D18), Color(0xFF1B2A23));

  const SurfaceTone(this.label, this.background, this.surface, this.surfaceHigh);
  final String label;
  final Color background;
  final Color surface;
  final Color surfaceHigh;
}

abstract final class Palette {
  static const Color saffron = Color(0xFFFF8A1F);

  static const List<AccentPreset> presets = [
    AccentPreset('Saffron', saffron),
    AccentPreset('Tomato', Color(0xFFF2453D)),
    AccentPreset('Basil', Color(0xFF3DBE7A)),
    AccentPreset('Burrata', Color(0xFFF3D9A4)),
    AccentPreset('Aegean', Color(0xFF3D8BFF)),
    AccentPreset('Fig', Color(0xFFA463F2)),
    AccentPreset('Rosé', Color(0xFFFF5C93)),
    AccentPreset('Olive Gold', Color(0xFFD4B13A)),
  ];

  /// Ingredient colours — fixed, independent of the user's accent.
  static const Color dough = Color(0xFFF1C98A);
  static const Color doughDark = Color(0xFFD9A35B);
  static const Color doughBaked = Color(0xFFC9853D);
}

extension ColorArgb on Color {
  /// 32-bit ARGB value (works across Flutter versions).
  // ignore: deprecated_member_use
  int get argb32 => value;
}
