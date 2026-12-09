import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:teamhub_app/router.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/ui/brand.dart';
import 'package:teamhub_app/ui/theme.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('logo-green theme', () {
    test('brand colours are green, not the old gold', () {
      for (final c in [AppColors.dark, AppColors.light]) {
        final hsv = HSVColor.fromColor(c.brand);
        expect(hsv.hue, inInclusiveRange(90, 150), reason: '${c.brand}');
      }
    });

    test('brand text/icons are readable on their surfaces (>= 4.5:1)', () {
      expect(
        _contrast(AppColors.dark.brand, AppColors.dark.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.dark.brand, AppColors.dark.surfaceContainerLow),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.light.brand, AppColors.light.surface1),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.light.brand, AppColors.light.background),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('filled buttons: label on brand fill is readable in both themes', () {
      for (final t in [AppTheme.dark, AppTheme.light]) {
        final c = t.extension<AppColors>()!;
        expect(
          _contrast(c.brand, t.colorScheme.onPrimaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('text is readable on the page background (>= 7:1)', () {
      expect(
        _contrast(AppColors.dark.textPrimary, AppColors.dark.background),
        greaterThanOrEqualTo(7),
      );
      expect(
        _contrast(AppColors.light.textPrimary, AppColors.light.background),
        greaterThanOrEqualTo(7),
      );
    });
  });

  testWidgets('bug tab is a plain icon: no standing glow', (tester) async {
    final adapter = FakeAdapter((o) {
      if (o.path == '/v1/spaces') {
        return jsonBody(pageJson([spaceJson('s1', 'فضا')]));
      }
      return jsonBody({'total': 0, 'channels': []});
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: shellOverrides(adapter: adapter, realtime: FakeRealtime()),
        child: TeamHubApp(router: buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    final bugIcon = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Symbols.pest_control),
    );
    expect(bugIcon, findsOneWidget);
    // No decorated box (the old glowing badge) between the destination and
    // the icon.
    final decorated = find.ancestor(
      of: bugIcon,
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            ((w.decoration is BoxDecoration) &&
                (w.decoration as BoxDecoration).boxShadow != null &&
                (w.decoration as BoxDecoration).shape == BoxShape.circle),
      ),
    );
    expect(decorated, findsNothing);
  });

  testWidgets('BrandSplash shows the lockup and progress', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const BrandSplash()),
    );
    await tester.pump();
    expect(find.byType(BrandLockup), findsOneWidget);
    expect(find.byKey(const Key('brand-splash-progress')), findsOneWidget);
  });
}
