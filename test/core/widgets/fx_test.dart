import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/widgets/fx/circular_reveal_transition.dart';
import 'package:portfolio/core/widgets/fx/fancy_card.dart';
import 'package:portfolio/core/widgets/fx/gradient_text.dart';
import 'package:portfolio/core/widgets/fx/reveal.dart';

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

/// The ClipRect a Reveal wraps its child in while it is still wiping in.
Finder _revealClip() =>
    find.descendant(of: find.byType(Reveal), matching: find.byType(ClipRect));

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  group('Reveal', () {
    testWidgets('wipes in, then drops its clip once fully shown', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const Reveal(child: Text('hello'))));
      // The visibility check runs after the first frame.
      await tester.pump();
      expect(_revealClip(), findsOneWidget);

      await tester.pumpAndSettle();
      expect(_revealClip(), findsNothing);
      expect(find.text('hello'), findsOneWidget);
    });

    testWidgets('holds back for its delay before moving', (tester) async {
      await tester.pumpWidget(
        _app(
          const Reveal(
            delay: Duration(milliseconds: 300),
            child: SizedBox(height: 100, child: Text('late')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final clip = tester.widget<ClipRect>(_revealClip());
      final rect = clip.clipper!.getClip(const Size(100, 100));
      expect(rect.height, 0, reason: 'still inside the delay');

      await tester.pumpAndSettle();
      expect(_revealClip(), findsNothing);
    });

    testWidgets('shows its end state at once under reduce motion', (
      tester,
    ) async {
      _reduceMotion(tester);
      await tester.pumpWidget(_app(const Reveal(child: Text('still'))));

      expect(_revealClip(), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('FancyCard', () {
    testWidgets('taps run onTap with a light haptic', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      var taps = 0;
      await tester.pumpWidget(
        _app(FancyCard(onTap: () => taps++, child: const Text('card'))),
      );
      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('is only announced as a button when it does something', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(_app(const FancyCard(child: Text('static'))));
      expect(
        tester.getSemantics(find.text('static')),
        isNot(matchesSemantics(isButton: true)),
      );

      await tester.pumpWidget(
        _app(FancyCard(onTap: () {}, child: const Text('action'))),
      );
      expect(find.bySemanticsLabel(RegExp('action')), findsOneWidget);
      expect(
        tester
            .getSemantics(find.text('action'))
            .getSemanticsData()
            .flagsCollection
            .isButton,
        isTrue,
      );

      semantics.dispose();
    });
  });

  group('CircularRevealTransition', () {
    Widget transition(double value) => _app(
      CircularRevealTransition(
        animation: AlwaysStoppedAnimation(value),
        origin: Alignment.topCenter,
        child: const Text('page'),
      ),
    );

    testWidgets('clips the page in a circle mid-way', (tester) async {
      await tester.pumpWidget(transition(0.5));
      expect(
        find.descendant(
          of: find.byType(CircularRevealTransition),
          matching: find.byType(ClipPath),
        ),
        findsOneWidget,
      );
    });

    testWidgets('hands back the bare page when done', (tester) async {
      await tester.pumpWidget(transition(1));
      expect(
        find.descendant(
          of: find.byType(CircularRevealTransition),
          matching: find.byType(ClipPath),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('GradientText paints with a shader, not a colour', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const GradientText('glow')));

    final text = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(text.style?.foreground?.shader, isNotNull);
    expect(text.style?.color, isNull);
  });
}
