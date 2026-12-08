import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/cart_controller.dart';
import '../builder/builder_screen.dart';
import '../cart/cart_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onBuild: () => _go(1)),
      const BuilderScreen(embedded: true),
      const CartScreen(embedded: true),
      FavoritesScreen(onBuild: () => _go(1)),
      const ProfileScreen(),
    ];
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < pages.length; i++)
              IgnorePointer(
                ignoring: i != _index,
                child: AnimatedOpacity(
                  opacity: i == _index ? 1 : 0,
                  duration: const Duration(milliseconds: 260),
                  child: AnimatedSlide(
                    offset: i == _index ? Offset.zero : const Offset(0, 0.015),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: TickerMode(enabled: i == _index, child: pages[i]),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: _NavBar(index: _index, onTap: _go),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.local_pizza_outlined, Icons.local_pizza_rounded, 'Build'),
    (Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, 'Cart'),
    (Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final cartCount = context.select<CartController, int>((c) => c.itemCount);
    return Container(
      decoration: BoxDecoration(
        color: pz.surface,
        border: Border(top: BorderSide(color: pz.outline)),
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          shrinkHeight: true,
          child: SizedBox(
            height: 66,
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == index,
                      label: _items[i].$3,
                      child: Pressable(
                        onTap: () => onTap(i),
                        haptic: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  width: i == index ? 54 : 40,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: i == index ? pz.accentSoft : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    i == index ? _items[i].$2 : _items[i].$1,
                                    size: 23,
                                    color: i == index ? pz.accent : pz.textMuted,
                                  ),
                                ),
                                if (i == 2 && cartCount > 0)
                                  Positioned(
                                    right: 2,
                                    top: -2,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(color: pz.accent, borderRadius: BorderRadius.circular(8)),
                                      child: Text('$cartCount',
                                          style: TextStyle(fontSize: 10, color: pz.onAccent, fontWeight: FontWeight.w800)),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                                color: i == index ? pz.text : pz.textMuted,
                              ),
                              child: Text(_items[i].$3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
