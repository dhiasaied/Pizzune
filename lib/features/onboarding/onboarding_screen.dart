import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/theme_controller.dart';
import '../builder/widgets/pizza_view.dart';
import '../shell/main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;
  int _step = 0;
  Timer? _timer;

  /// The pizza builds itself, topping by topping, then starts over.
  static const _sequence = <PizzaConfig>[
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato'),
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'mozzarella': Amount.regular}),
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'mozzarella': Amount.regular, 'pepperoni': Amount.regular}),
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'mozzarella': Amount.regular, 'pepperoni': Amount.regular, 'mushroom': Amount.light}),
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'mozzarella': Amount.regular, 'pepperoni': Amount.regular, 'mushroom': Amount.light, 'olive': Amount.light}),
    PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'mozzarella': Amount.regular, 'pepperoni': Amount.regular, 'mushroom': Amount.light, 'olive': Amount.light, 'basil': Amount.regular}),
  ];

  static const _copy = [
    ('Build your ', 'pizza', 'Pick a crust, spread a sauce and pile on 30+ toppings — exactly how you like it.'),
    ('Watch it come ', 'alive', 'Every choice lands on your pizza in real time, with live pricing as you go.'),
    ('Make it ', 'yours', 'Choose your own colours. Pizzune adapts its whole look to your taste.'),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      setState(() => _step = (_step + 1) % (_sequence.length + 2));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<SharedPreferences>().setBool(PizzuneApp.onboardedKey, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final config = _sequence[min(_step, _sequence.length - 1)];
    final last = _page == _copy.length - 1;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                child: Row(children: [
                  const Wordmark(),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: last ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(onPressed: last ? null : _finish, child: const Text('Skip')),
                  ),
                ]),
              ),
              Expanded(
                flex: 5,
                child: LayoutBuilder(builder: (context, box) {
                  final d = min(box.maxWidth * 0.86, box.maxHeight * 0.9);
                  return Stack(alignment: Alignment.center, children: [
                    Container(
                      width: d * 1.1,
                      height: d * 1.1,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [pz.accent.withValues(alpha: 0.28), Colors.transparent]),
                      ),
                    ),
                    PizzaView(config: config, diameter: d, animated: true, spin: _step),
                  ]);
                }),
              ),
              Expanded(
                flex: 4,
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _copy.length,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        AccentTitle(lead: _copy[i].$1, accent: _copy[i].$2),
                        const SizedBox(height: 14),
                        Text(_copy[i].$3, style: context.text.bodyMedium?.copyWith(color: pz.textMuted, height: 1.5)),
                        if (i == 2) ...[
                          const SizedBox(height: 18),
                          const _MiniSwatches(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 20, 20),
                child: Row(children: [
                  for (var i = 0; i < _copy.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? pz.accent : pz.surfaceHigh,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  AccentButton(
                    label: last ? 'Get started' : 'Next',
                    expand: false,
                    height: 56,
                    icon: last ? Icons.local_pizza_rounded : null,
                    onTap: last
                        ? _finish
                        : () => _pages.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSwatches extends StatelessWidget {
  const _MiniSwatches();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final p in Palette.presets.take(6))
          Semantics(
            button: true,
            label: '${p.name} accent',
            child: Pressable(
              onTap: () => theme.setAccent(p.color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: p.color.argb32 == theme.accent.argb32 ? context.pz.text : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
