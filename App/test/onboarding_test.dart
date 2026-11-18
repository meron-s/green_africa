import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/onboarding.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OnboardingScreen Widget Tests', () {
    final screenSizes = [
      const Size(360, 800),  // Standard Android
      const Size(393, 852),  // Modern iPhone / high-res Android
      const Size(412, 915),  // Pixel 7/8
      const Size(472, 1024), // User's device viewport in screenshot
    ];

    for (final size in screenSizes) {
      testWidgets('renders cleanly without overflow on ${size.width}x${size.height}', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: OnboardingScreen(),
          ),
        );
        await tester.pump();

        // 1. Verify Slide 1 text
        expect(find.text('ETHIOPIAN ORGANICS'), findsOneWidget);
        expect(find.text('Highland\nFreshness'), findsOneWidget);
        expect(
          find.text('Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.'),
          findsOneWidget,
        );

        // 2. Verify swoosh decorative image is NOT present
        final swooshFinder = find.byWidgetPredicate((widget) {
          if (widget is Image && widget.image is AssetImage) {
            return (widget.image as AssetImage).assetName.contains('swoosh');
          }
          return false;
        });
        expect(swooshFinder, findsNothing);

        // 3. Verify NEXT button
        expect(find.text('NEXT'), findsOneWidget);
        expect(find.text('SKIP'), findsOneWidget);

        // Verify no RenderFlex overflow
        expect(tester.takeException(), isNull);

        // 4. Tap NEXT to transition to Slide 2
        await tester.tap(find.text('NEXT'));
        await tester.pumpAndSettle();

        // 5. Verify Slide 2 text
        expect(find.text('FARM TO TABLE'), findsOneWidget);
        expect(find.text('24h Rapid\nSupply'), findsOneWidget);
        expect(
          find.text('Our efficient supply chain ensures your produce arrives within 24 hours of harvest.'),
          findsOneWidget,
        );

        // 6. Verify GET STARTED button on Slide 2
        expect(find.text('GET STARTED'), findsOneWidget);

        // Verify swoosh still not present
        expect(swooshFinder, findsNothing);

        // Verify no RenderFlex overflow on Slide 2
        expect(tester.takeException(), isNull);
      });
    }
  });
}
