import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pizzune/app.dart';
import 'package:pizzune/state/cart_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text, skipOffstage: false).last;
  await t.ensureVisible(f);
  await settle(t);
  await t.tap(f);
  await settle(t);
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('onboarding → build a pizza → add to cart → checkout → tracking', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cart = CartController(stageInterval: const Duration(seconds: 1));
    await tester.pumpWidget(PizzuneApp(prefs: prefs, cartController: cart));
    await settle(tester);

    // Onboarding.
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(prefs.getBool(PizzuneApp.onboardedKey), isTrue);

    // Home → Build tab.
    expect(find.text('Signature pizzas'), findsOneWidget);
    await tester.tap(find.text('Build').last);
    await settle(tester);
    expect(find.text('Build your '), findsNothing); // rich text, check category chips instead
    expect(find.text('Crust'), findsWidgets);

    // Add cheese and pepperoni.
    await tapText(tester, 'Cheese');
    await tapText(tester, 'Mozzarella');
    expect(find.text('Extra'), findsOneWidget);
    await tester.tap(find.text('Extra'));
    await settle(tester);
    await tapText(tester, 'Meat');
    await tapText(tester, 'Pepperoni');

    await tester.tap(find.text('Add to order').last);
    await settle(tester);
    expect(cart.itemCount, 1);
    expect(cart.lines.first.config.toppings.length, 2);

    // Let the "added" snackbar clear before checking out.
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    // Cart tab → checkout.
    await tester.tap(find.text('Cart').last);
    await settle(tester);
    await tester.tap(find.text('Checkout').last);
    await settle(tester);
    await tester.tap(find.text('Place order'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(cart.orders.length, 1);
    expect(find.textContaining('received'), findsWidgets);

    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('theme sheet changes the accent everywhere', (tester) async {
    final semantics = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({PizzuneApp.onboardedKey: true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PizzuneApp(prefs: prefs));
    await settle(tester);
    await tester.tap(find.byTooltip('Theme colours').first);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('Basil accent')).first);
    await settle(tester);
    final ctx = tester.element(find.text('Signature pizzas'));
    expect(Theme.of(ctx).colorScheme.primary, const Color(0xFF3DBE7A));
    semantics.dispose();
  });
}
