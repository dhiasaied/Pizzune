import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/pricing.dart';
import '../theme/pz_colors.dart';

/// Scales down slightly while pressed — the tactile feel used app-wide.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.95, this.haptic = true});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Round icon button with a soft surface, optional badge.
class PzIconButton extends StatelessWidget {
  const PzIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.badge,
    this.active = false,
    this.size = 44,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int? badge;
  final bool active;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    Widget button = Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active ? pz.accent : pz.surface,
          shape: BoxShape.circle,
          border: Border.all(color: active ? Colors.transparent : pz.outline),
        ),
        child: Icon(icon, size: size * 0.46, color: active ? pz.onAccent : pz.text),
      ),
    );
    if (badge != null && badge! > 0) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: -2,
            top: -2,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(badge),
              tween: Tween(begin: 1.6, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.elasticOut,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pz.accent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: pz.background, width: 2),
                ),
                child: Text('$badge',
                    style: TextStyle(color: pz.onAccent, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      );
    }
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Primary call-to-action: full-width accent pill.
class AccentButton extends StatelessWidget {
  const AccentButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.trailing,
    this.height = 60,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? trailing;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final enabled = onTap != null;
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : 0.45,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            gradient: pz.accentGradient,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: [
              BoxShadow(color: pz.accent.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, color: pz.onAccent, size: 22), const SizedBox(width: 10)],
              Flexible(
                fit: expand && trailing != null ? FlexFit.tight : FlexFit.loose,
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelLarge?.copyWith(color: pz.onAccent)),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// A price that rolls when it changes.
class AnimatedPrice extends StatelessWidget {
  const AnimatedPrice(this.value, {super.key, this.style});
  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        money(v),
        style: (style ?? const TextStyle()).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: context.text.titleLarge)),
        if (action != null)
          Pressable(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(action!, style: TextStyle(color: context.pz.accent, fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

/// Rich "Build your *pizza*" style title with an accent word.
class AccentTitle extends StatelessWidget {
  const AccentTitle({super.key, required this.lead, required this.accent, this.style});
  final String lead;
  final String accent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.text.displaySmall!;
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: lead),
        TextSpan(text: accent, style: TextStyle(color: context.pz.accent, fontStyle: FontStyle.italic)),
      ]),
      style: base,
    );
  }
}

/// The Pizzune wordmark.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: BoxDecoration(gradient: pz.accentGradient, shape: BoxShape.circle),
          child: CustomPaint(painter: _SlicePainter(pz.onAccent)),
        ),
        SizedBox(width: size * 0.3),
        Text(
          'Pizzune',
          style: TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            fontSize: size,
            color: pz.accent,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _SlicePainter extends CustomPainter {
  _SlicePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.3;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-r, -r * 0.8), c + Offset(0, r * 1.1), p);
    canvas.drawLine(c + Offset(r, -r * 0.8), c + Offset(0, r * 1.1), p);
    canvas.drawLine(c + Offset(-r, -r * 0.8), c + Offset(r, -r * 0.8), p);
    canvas.drawCircle(c + Offset(0, -r * 0.15), size.width * 0.06, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SlicePainter oldDelegate) => oldDelegate.color != color;
}

/// Constrains content on tablets / desktop so phone layouts stay elegant.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 560, this.shrinkHeight = false});
  final Widget child;
  final double maxWidth;

  /// Size to the child's height instead of filling the parent (bars, sheets).
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: shrinkHeight ? 1 : null,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// Fade-through route used for most navigation.
Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void showPzSnack(BuildContext context, String message, {IconData icon = Icons.check_circle_rounded, SnackBarAction? action}) {
  final pz = context.pz;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      duration: const Duration(milliseconds: 2400),
      action: action,
      content: Row(children: [
        Icon(icon, color: pz.accent, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
    ));
}
