import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/cart_controller.dart';
import '../../state/favorites_controller.dart';
import '../../state/theme_controller.dart';
import '../orders/orders_screen.dart';
import 'theme_studio.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final theme = context.watch<ThemeController>();
    final orders = context.select<CartController, int>((c) => c.orders.length);
    final favs = context.select<FavoritesController, int>((f) => f.items.length);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              Row(children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(gradient: pz.accentGradient, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text('G',
                      style: TextStyle(
                          fontFamily: 'serif', fontSize: 30, fontWeight: FontWeight.w800, color: pz.onAccent)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Guest', style: context.text.headlineSmall),
                    Text('Pizzune Club · Gold', style: TextStyle(color: pz.accent, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ]),
              const SizedBox(height: 22),
              Row(children: [
                _Stat(value: '$orders', label: 'Orders'),
                const SizedBox(width: 12),
                _Stat(value: '$favs', label: 'Favourites'),
                const SizedBox(width: 12),
                const _Stat(value: '240', label: 'Points'),
              ]),
              const SizedBox(height: 26),
              Text('Personalise', style: context.text.titleMedium),
              const SizedBox(height: 12),
              _ThemeCard(onOpen: () => Navigator.push(context, fadeRoute(const ThemeStudioScreen()))),
              const SizedBox(height: 12),
              _Tile(
                icon: theme.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                title: 'Dark appearance',
                trailing: Switch(value: theme.isDark, onChanged: theme.setDark),
              ),
              const SizedBox(height: 26),
              Text('Account', style: context.text.titleMedium),
              const SizedBox(height: 12),
              _Tile(
                icon: Icons.receipt_long_outlined,
                title: 'My orders',
                onTap: () => Navigator.push(context, fadeRoute(const OrdersScreen())),
              ),
              _Tile(icon: Icons.location_on_outlined, title: 'Addresses', subtitle: '12 Via Roma', onTap: () => _soon(context)),
              _Tile(icon: Icons.notifications_none_rounded, title: 'Notifications', onTap: () => _soon(context)),
              _Tile(icon: Icons.help_outline_rounded, title: 'Help & support', onTap: () => _soon(context)),
              const SizedBox(height: 20),
              Center(child: Text('Pizzune v1.0.0', style: context.text.bodySmall)),
            ],
          ),
        ),
      ),
    );
  }

  void _soon(BuildContext context) => showPzSnack(context, 'Coming soon', icon: Icons.schedule_rounded);
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final theme = context.watch<ThemeController>();
    return Pressable(
      scale: 0.98,
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: pz.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: pz.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.palette_rounded, color: pz.accent),
              const SizedBox(width: 12),
              const Expanded(child: Text('Theme Studio', style: TextStyle(fontWeight: FontWeight.w700))),
              Icon(Icons.chevron_right_rounded, color: pz.textMuted),
            ]),
            const SizedBox(height: 14),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in Palette.presets)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Semantics(
                        button: true,
                        label: '${p.name} accent',
                        child: Pressable(
                          onTap: () => theme.setAccent(p.color),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: p.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.color.argb32 == theme.accent.argb32 ? pz.text : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: pz.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: pz.outline),
        ),
        child: Column(children: [
          Text(value, style: context.text.headlineSmall?.copyWith(color: pz.accent)),
          const SizedBox(height: 2),
          Text(label, style: context.text.bodySmall),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, this.subtitle, this.trailing, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        scale: 0.98,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: pz.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: pz.outline),
          ),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: pz.accentSoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: pz.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (subtitle != null) Text(subtitle!, style: context.text.bodySmall),
              ]),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: pz.textMuted),
          ]),
        ),
      ),
    );
  }
}
