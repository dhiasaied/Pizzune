import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/models.dart';

/// Procedural, resolution-independent pizza artwork. Every ingredient is drawn
/// from code, so the app ships with no image assets and stays crisp at any
/// size or pixel density.

const double _tau = pi * 2;

int _seedOf(String s) => s.codeUnits.fold(17, (h, c) => (h * 31 + c) & 0x7fffffff);

/// A smooth closed organic shape around [c].
Path blobPath(Offset c, double r, Random rng, {int points = 8, double wobble = 0.3}) {
  final pts = List.generate(points, (k) {
    final a = k / points * _tau;
    final rr = r * (1 - wobble / 2 + rng.nextDouble() * wobble);
    return c + Offset(cos(a) * rr, sin(a) * rr);
  });
  Offset mid(Offset a, Offset b) => (a + b) / 2;
  final start = mid(pts.last, pts.first);
  final path = Path()..moveTo(start.dx, start.dy);
  for (var k = 0; k < points; k++) {
    final p = pts[k];
    final m = mid(p, pts[(k + 1) % points]);
    path.quadraticBezierTo(p.dx, p.dy, m.dx, m.dy);
  }
  return path..close();
}

// ─────────────────────────────────────────────────────────────────────────────
// Base: crust + sauce
// ─────────────────────────────────────────────────────────────────────────────

class PizzaBasePainter extends CustomPainter {
  PizzaBasePainter({
    required this.crust,
    required this.crustColor,
    required this.sauceColor,
    required this.rimWidth,
    this.stuffed = false,
  });

  final String crust;
  final Color crustColor;
  final Color sauceColor;
  final double rimWidth;
  final bool stuffed;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final rng = Random(_seedOf(crust));

    // Dough disk with a baked, slightly uneven edge.
    final edge = blobPath(c, r * 0.985, rng, points: 28, wobble: 0.035);
    canvas.drawPath(
      edge,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(crustColor, Colors.white, 0.15)!,
            crustColor,
            Color.lerp(crustColor, const Color(0xFF7A3E12), 0.45)!,
          ],
          stops: const [0.55, 0.86, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // Leopard char spots on the cornicione.
    final char = Paint()..color = const Color(0xFF5A2A0C).withValues(alpha: 0.38);
    for (var i = 0; i < 26; i++) {
      final a = rng.nextDouble() * _tau;
      final d = r * (1 - rimWidth * (0.25 + rng.nextDouble() * 0.55));
      canvas.drawPath(
        blobPath(c + Offset(cos(a), sin(a)) * d, r * (0.012 + rng.nextDouble() * 0.022), rng, points: 6, wobble: 0.6),
        char,
      );
    }

    // Rim highlight.
    canvas.drawCircle(
      c,
      r * (1 - rimWidth * 0.45),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * rimWidth * 0.35
        ..color = Colors.white.withValues(alpha: 0.10),
    );

    if (stuffed) {
      canvas.drawCircle(
        c,
        r * (1 - rimWidth * 0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.03
          ..color = const Color(0xFFFFF1C9).withValues(alpha: 0.75),
      );
    }

    // Sauce with a hand-spread edge.
    final sauceR = r * (1 - rimWidth);
    final sauce = blobPath(c, sauceR, Random(_seedOf('sauce$crust')), points: 22, wobble: 0.06);
    canvas.drawPath(
      sauce,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(sauceColor, Colors.white, 0.08)!,
            sauceColor,
            Color.lerp(sauceColor, Colors.black, 0.25)!,
          ],
          stops: const [0.2, 0.8, 1],
        ).createShader(Rect.fromCircle(center: c, radius: sauceR)),
    );

    // Sauce texture.
    final speck = Paint()..color = Color.lerp(sauceColor, Colors.black, 0.3)!.withValues(alpha: 0.35);
    final srng = Random(7);
    for (var i = 0; i < 40; i++) {
      final a = srng.nextDouble() * _tau;
      final d = sqrt(srng.nextDouble()) * sauceR * 0.92;
      canvas.drawCircle(c + Offset(cos(a), sin(a)) * d, r * 0.008 * (1 + srng.nextDouble()), speck);
    }
  }

  @override
  bool shouldRepaint(PizzaBasePainter oldDelegate) =>
      oldDelegate.crustColor != crustColor || oldDelegate.sauceColor != sauceColor || oldDelegate.rimWidth != rimWidth || oldDelegate.stuffed != stuffed;
}

// ─────────────────────────────────────────────────────────────────────────────
// Toppings
// ─────────────────────────────────────────────────────────────────────────────

/// Relative size (fraction of pizza radius) for one piece of each style.
double _pieceSize(ToppingStyle s) => switch (s) {
      ToppingStyle.cheeseMelt => 0.13,
      ToppingStyle.cheeseShaved => 0.06,
      ToppingStyle.cheeseBlue => 0.09,
      ToppingStyle.pepperoni => 0.105,
      ToppingStyle.ham => 0.12,
      ToppingStyle.bacon => 0.07,
      ToppingStyle.chicken => 0.075,
      ToppingStyle.sausage => 0.04,
      ToppingStyle.mushroom => 0.075,
      ToppingStyle.olive => 0.04,
      ToppingStyle.pepperStrip => 0.085,
      ToppingStyle.onion => 0.08,
      ToppingStyle.tomato => 0.065,
      ToppingStyle.basil => 0.07,
      ToppingStyle.corn => 0.03,
      ToppingStyle.jalapeno => 0.045,
      ToppingStyle.shrimp => 0.075,
      ToppingStyle.tuna => 0.06,
      ToppingStyle.anchovy => 0.09,
      ToppingStyle.calamari => 0.05,
      ToppingStyle.crust || ToppingStyle.sauce => 0.1,
    };

/// Scatters an ingredient over the sauce. Positions are deterministic per
/// ingredient, and higher amounts reveal *more* of the same sequence, so going
/// from Light → Extra adds pieces rather than reshuffling them.
class ToppingPainter extends CustomPainter {
  ToppingPainter({required this.ingredient, required this.amount, this.spread = 0.8});

  final Ingredient ingredient;
  final Amount amount;

  /// Radius (fraction of pizza radius) inside which pieces land.
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final count = max(1, (ingredient.baseCount * amount.countFactor).round());
    final rng = Random(_seedOf(ingredient.id));
    final piece = _pieceSize(ingredient.style) * r;
    // Burrata pieces are larger, fewer, and stay nearer the middle.
    final sizeBoost = ingredient.id == 'burrata' ? 1.7 : 1.0;

    // Low-discrepancy layout: golden-angle spiral with per-ingredient jitter.
    final offset = rng.nextDouble() * _tau;
    const golden = 2.39996323;
    final total = (ingredient.baseCount * Amount.extra.countFactor).round();
    for (var i = 0; i < count; i++) {
      final t = (i + 0.5 + rng.nextDouble() * 0.6) / total;
      final d = sqrt(t.clamp(0.0, 1.0)) * r * spread;
      final a = offset + i * golden + (rng.nextDouble() - 0.5) * 0.5;
      final pos = c + Offset(cos(a), sin(a)) * d;
      final rot = rng.nextDouble() * _tau;
      final s = piece * sizeBoost * (0.85 + rng.nextDouble() * 0.3);
      drawPiece(canvas, ingredient, pos, s, rot, rng);
    }
  }

  @override
  bool shouldRepaint(ToppingPainter oldDelegate) => oldDelegate.ingredient.id != ingredient.id || oldDelegate.amount != amount;
}

/// Draws a single piece of [ing] centred at [p] with radius [s].
void drawPiece(Canvas canvas, Ingredient ing, Offset p, double s, double rot, Random rng) {
  final main = ing.color;
  final second = ing.secondary ?? Color.lerp(main, Colors.black, 0.25)!;
  final fill = Paint()..isAntiAlias = true;
  final shadow = Paint()
    ..color = Colors.black.withValues(alpha: 0.22)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.12);

  canvas.save();
  canvas.translate(p.dx, p.dy);
  canvas.rotate(rot);

  switch (ing.style) {
    case ToppingStyle.cheeseMelt:
      final path = blobPath(Offset.zero, s, rng, points: 9, wobble: 0.45);
      canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.08)), shadow);
      canvas.drawPath(
        path,
        fill
          ..shader = RadialGradient(colors: [main, Color.lerp(main, second, 0.7)!], stops: const [0.55, 1])
              .createShader(Rect.fromCircle(center: Offset.zero, radius: s)),
      );
      fill.shader = null;
      final brown = Paint()..color = second.withValues(alpha: 0.55);
      for (var i = 0; i < 2; i++) {
        canvas.drawCircle(Offset((rng.nextDouble() - .5) * s, (rng.nextDouble() - .5) * s), s * 0.12, brown);
      }

    case ToppingStyle.cheeseShaved:
      final path = Path()
        ..moveTo(-s, -s * 0.3)
        ..lineTo(s * 0.8, -s * 0.5)
        ..lineTo(s, s * 0.2)
        ..lineTo(-s * 0.7, s * 0.45)
        ..close();
      canvas.drawPath(path.shift(Offset(s * 0.06, s * 0.1)), shadow);
      canvas.drawPath(path, fill..color = main);
      canvas.drawLine(Offset(-s * 0.6, 0), Offset(s * 0.6, -s * 0.15),
          Paint()..color = second..strokeWidth = s * 0.12..strokeCap = StrokeCap.round);

    case ToppingStyle.cheeseBlue:
      final path = blobPath(Offset.zero, s, rng, points: 7, wobble: 0.5);
      canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.08)), shadow);
      canvas.drawPath(path, fill..color = main);
      final vein = Paint()..color = second;
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(Offset((rng.nextDouble() - .5) * s * 1.2, (rng.nextDouble() - .5) * s * 1.2), s * 0.1, vein);
      }

    case ToppingStyle.pepperoni:
      canvas.drawCircle(Offset(s * 0.06, s * 0.1), s, shadow);
      canvas.drawCircle(
        Offset.zero,
        s,
        fill
          ..shader = RadialGradient(colors: [main, Color.lerp(main, second, 0.4)!, second], stops: const [0, 0.78, 1])
              .createShader(Rect.fromCircle(center: Offset.zero, radius: s)),
      );
      fill.shader = null;
      final fat = Paint()..color = const Color(0xFFE77A62).withValues(alpha: 0.7);
      for (var i = 0; i < 6; i++) {
        final a = rng.nextDouble() * _tau;
        canvas.drawCircle(Offset(cos(a), sin(a)) * s * rng.nextDouble() * 0.7, s * 0.07, fat);
      }
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: s * 0.72), -2.4, 1.1, false,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.1..color = Colors.white.withValues(alpha: 0.18));

    case ToppingStyle.ham:
      final path = blobPath(Offset.zero, s, rng, points: 7, wobble: 0.55);
      canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.08)), shadow);
      canvas.drawPath(path, fill..color = main);
      final streak = Path()
        ..moveTo(-s * 0.7, s * 0.1)
        ..quadraticBezierTo(0, -s * 0.5, s * 0.75, s * 0.05);
      canvas.drawPath(streak,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.22..strokeCap = StrokeCap.round..color = second);

    case ToppingStyle.bacon:
      final len = s * 2.3;
      final w = s * 0.75;
      Path wave(double y0, double amp) {
        final path = Path()..moveTo(-len / 2, y0);
        for (var k = 1; k <= 8; k++) {
          final x = -len / 2 + len * k / 8;
          path.lineTo(x, y0 + (k.isEven ? amp : -amp));
        }
        return path;
      }
      final body = wave(-w / 2, s * 0.08);
      final bottom = wave(w / 2, s * 0.08);
      final metrics = bottom.computeMetrics().first;
      final pts = List.generate(9, (k) => metrics.getTangentForOffset(metrics.length * (8 - k) / 8)!.position);
      for (final pt in pts) {
        body.lineTo(pt.dx, pt.dy);
      }
      body.close();
      canvas.drawPath(body.shift(Offset(s * 0.06, s * 0.1)), shadow);
      canvas.drawPath(body, fill..color = main);
      canvas.drawPath(wave(0, s * 0.06),
          Paint()..style = PaintingStyle.stroke..strokeWidth = w * 0.28..color = second);

    case ToppingStyle.chicken:
      final path = blobPath(Offset.zero, s, rng, points: 7, wobble: 0.35);
      canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.08)), shadow);
      canvas.drawPath(path, fill..color = main);
      final grill = Paint()
        ..color = second.withValues(alpha: 0.8)
        ..strokeWidth = s * 0.16
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(-s * 0.55, -s * 0.2), Offset(s * 0.35, -s * 0.55), grill);
      canvas.drawLine(Offset(-s * 0.35, s * 0.4), Offset(s * 0.55, s * 0.05), grill);

    case ToppingStyle.sausage:
      for (var i = 0; i < 3; i++) {
        final o = Offset(cos(i * 2.1), sin(i * 2.1)) * s * 0.7;
        final path = blobPath(o, s * 0.75, rng, points: 6, wobble: 0.5);
        canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.1)), shadow);
        canvas.drawPath(path, fill..color = i == 1 ? second : main);
      }

    case ToppingStyle.mushroom:
      final cap = Path()
        ..moveTo(-s, 0)
        ..cubicTo(-s, -s * 1.2, s, -s * 1.2, s, 0)
        ..quadraticBezierTo(s * 0.5, s * 0.15, s * 0.3, s * 0.12)
        ..lineTo(s * 0.32, s * 0.9)
        ..quadraticBezierTo(0, s * 1.05, -s * 0.32, s * 0.9)
        ..lineTo(-s * 0.3, s * 0.12)
        ..quadraticBezierTo(-s * 0.5, s * 0.15, -s, 0)
        ..close();
      canvas.drawPath(cap.shift(Offset(s * 0.05, s * 0.1)), shadow);
      canvas.drawPath(cap, fill..color = main);
      canvas.drawPath(cap,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.14..color = second);

    case ToppingStyle.olive:
      canvas.drawCircle(Offset(s * 0.05, s * 0.1), s, shadow);
      canvas.drawCircle(Offset.zero, s * 0.75,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.5..color = main);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: s * 0.75), -2.2, 0.9, false,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.14..color = Colors.white.withValues(alpha: 0.35));

    case ToppingStyle.pepperStrip:
      final colors = [main, second, const Color(0xFFD7372A)];
      final color = colors[rng.nextInt(colors.length)];
      final rect = Rect.fromCircle(center: Offset(0, s * 0.6), radius: s * 1.1);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.34
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect.shift(Offset(s * 0.05, s * 0.1)), -2.4, 1.7, false, stroke..color = Colors.black26);
      canvas.drawArc(rect, -2.4, 1.7, false, stroke..color = color);

    case ToppingStyle.onion:
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.16
        ..strokeCap = StrokeCap.round
        ..color = main;
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: s), -2.6, 2.2, false, stroke);
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: s * 0.7), -2.4, 1.8, false,
          stroke..color = Color.lerp(main, Colors.white, 0.4)!);

    case ToppingStyle.tomato:
      canvas.drawCircle(Offset(s * 0.06, s * 0.1), s, shadow);
      canvas.drawCircle(Offset.zero, s, fill..color = main);
      canvas.drawCircle(Offset.zero, s * 0.72, fill..color = Color.lerp(main, second, 0.45)!);
      final seed = Paint()..color = const Color(0xFFFFE6A8);
      for (var i = 0; i < 4; i++) {
        final a = i / 4 * _tau + 0.4;
        canvas.drawOval(Rect.fromCenter(center: Offset(cos(a), sin(a)) * s * 0.38, width: s * 0.2, height: s * 0.13), seed);
      }
      canvas.drawCircle(Offset.zero, s * 0.14, fill..color = main);

    case ToppingStyle.basil:
      final leaf = Path()
        ..moveTo(-s * 1.1, 0)
        ..quadraticBezierTo(-s * 0.2, -s * 0.95, s * 1.1, 0)
        ..quadraticBezierTo(-s * 0.2, s * 0.95, -s * 1.1, 0)
        ..close();
      canvas.drawPath(leaf.shift(Offset(s * 0.05, s * 0.1)), shadow);
      canvas.drawPath(
        leaf,
        fill
          ..shader = LinearGradient(colors: [main, second]).createShader(Rect.fromCircle(center: Offset.zero, radius: s)),
      );
      fill.shader = null;
      canvas.drawLine(Offset(-s * 0.9, 0), Offset(s * 0.9, 0),
          Paint()..color = second.withValues(alpha: 0.8)..strokeWidth = s * 0.07);

    case ToppingStyle.corn:
      final kernel = Paint()..color = main;
      final hi = Paint()..color = Colors.white.withValues(alpha: 0.35);
      for (var i = 0; i < 3; i++) {
        final o = Offset((i - 1) * s * 1.1, (i.isOdd ? -1 : 1) * s * 0.4);
        final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: s * 1.1, height: s * 1.2), Radius.circular(s * 0.4));
        canvas.drawRRect(rr.shift(Offset(s * 0.06, s * 0.12)), shadow);
        canvas.drawRRect(rr, kernel);
        canvas.drawCircle(o + Offset(-s * 0.2, -s * 0.25), s * 0.18, hi);
      }

    case ToppingStyle.jalapeno:
      canvas.drawCircle(Offset(s * 0.05, s * 0.1), s, shadow);
      canvas.drawCircle(Offset.zero, s, fill..color = main);
      canvas.drawCircle(Offset.zero, s * 0.72, fill..color = second);
      final seed = Paint()..color = const Color(0xFFF6F1D0);
      for (var i = 0; i < 5; i++) {
        final a = i / 5 * _tau;
        canvas.drawCircle(Offset(cos(a), sin(a)) * s * 0.33, s * 0.11, seed);
      }

    case ToppingStyle.shrimp:
      final rect = Rect.fromCircle(center: Offset.zero, radius: s * 0.7);
      final body = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.55
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect.shift(Offset(s * 0.06, s * 0.1)), 0.3, 4.4, false, body..color = Colors.black26);
      canvas.drawArc(rect, 0.3, 4.4, false, body..color = main);
      final seg = Paint()
        ..color = second
        ..strokeWidth = s * 0.08;
      for (var k = 0; k < 5; k++) {
        final a = 0.7 + k * 0.85;
        canvas.drawLine(Offset(cos(a), sin(a)) * s * 0.45, Offset(cos(a), sin(a)) * s * 0.95, seg);
      }
      final tail = Offset(cos(0.3), sin(0.3)) * s * 0.7;
      canvas.drawPath(
        Path()
          ..moveTo(tail.dx, tail.dy)
          ..lineTo(tail.dx + s * 0.55, tail.dy + s * 0.15)
          ..lineTo(tail.dx + s * 0.25, tail.dy + s * 0.5)
          ..close(),
        Paint()..color = const Color(0xFFE2512B),
      );

    case ToppingStyle.tuna:
      for (var i = 0; i < 3; i++) {
        final o = Offset(cos(i * 2.3), sin(i * 2.3)) * s * 0.5;
        final path = blobPath(o, s * 0.7, rng, points: 6, wobble: 0.6);
        canvas.drawPath(path.shift(Offset(s * 0.05, s * 0.08)), shadow);
        canvas.drawPath(path, fill..color = i.isEven ? main : second);
      }

    case ToppingStyle.anchovy:
      final rect = Rect.fromCenter(center: Offset.zero, width: s * 2.2, height: s * 0.5);
      canvas.drawOval(rect.shift(Offset(s * 0.05, s * 0.1)), shadow);
      canvas.drawOval(rect, fill..color = main);
      canvas.drawLine(Offset(-s * 0.85, 0), Offset(s * 0.85, 0),
          Paint()..color = second..strokeWidth = s * 0.12..strokeCap = StrokeCap.round);

    case ToppingStyle.calamari:
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.42;
      canvas.drawCircle(Offset(s * 0.05, s * 0.1), s * 0.8, ring..color = Colors.black26);
      canvas.drawCircle(Offset.zero, s * 0.8, ring..color = main);
      canvas.drawCircle(Offset.zero, s * 0.62,
          Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.08..color = second);

    case ToppingStyle.crust:
    case ToppingStyle.sauce:
      break;
  }
  canvas.restore();
}

// ─────────────────────────────────────────────────────────────────────────────
// Ingredient thumbnails
// ─────────────────────────────────────────────────────────────────────────────

class IngredientThumbPainter extends CustomPainter {
  IngredientThumbPainter(this.ingredient);
  final Ingredient ingredient;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    switch (ingredient.style) {
      case ToppingStyle.crust:
        PizzaBasePainter(
          crust: ingredient.id,
          crustColor: ingredient.color,
          sauceColor: const Color(0xFFF3D9A6),
          rimWidth: ingredient.rimWidth * 1.6,
          stuffed: ingredient.id == 'stuffed',
        ).paint(canvas, size);
      case ToppingStyle.sauce:
        canvas.drawCircle(c, r * 0.92, Paint()..color = const Color(0xFFE9BE7C));
        final swirl = blobPath(c, r * 0.72, Random(_seedOf(ingredient.id)), points: 10, wobble: 0.18);
        canvas.drawPath(
          swirl,
          Paint()
            ..shader = RadialGradient(colors: [
              Color.lerp(ingredient.color, Colors.white, 0.15)!,
              Color.lerp(ingredient.color, Colors.black, 0.2)!,
            ]).createShader(Rect.fromCircle(center: c, radius: r)),
        );
      default:
        final rng = Random(_seedOf(ingredient.id));
        final big = _pieceSize(ingredient.style) * r * 4.5;
        drawPiece(canvas, ingredient, c, big.clamp(r * 0.4, r * 0.6), -0.4, rng);
    }
  }

  @override
  bool shouldRepaint(IngredientThumbPainter oldDelegate) => oldDelegate.ingredient.id != ingredient.id;
}
