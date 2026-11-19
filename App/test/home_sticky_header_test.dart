import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

class _ProductsNotifierMock extends ProductsNotifier {
  final List<Product> _mockList;
  _ProductsNotifierMock(this._mockList);

  @override
  Future<List<Product>> build() async => _mockList;
}

void main() {
  setUpAll(() {
    try {
      dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:4000\n');
    } catch (_) {}
  });

  const testScreens = [
    Size(320, 640), // Compact Android phone
    Size(360, 800), // Standard Android phone (e.g., Galaxy A32/A54)
    Size(393, 852), // Modern Android phone / standard density
    Size(412, 915), // High-res Android device (Pixel 7 / S23+)
  ];

  final mockProducts = List.generate(
    20,
    (i) => Product(
      id: 'prod_$i',
      name: 'Product $i Test Item',
      description: 'High quality fresh farm produce from Ethiopia',
      price: 150.0 + (i * 20),
      image: '',
      category: 'Fruits',
      isAvailable: true,
      stockCount: 10,
    ),
  );

  Widget createHomeScreen() {
    return ProviderScope(
      overrides: [
        productsProvider.overrideWith(() => _ProductsNotifierMock(mockProducts)),
      ],
      child: const MaterialApp(
        home: HomePage(),
      ),
    );
  }

  for (final screenSize in testScreens) {
    testWidgets('HomePage sticky header remains fixed during scroll on ${screenSize.width}x${screenSize.height}', (tester) async {
      tester.view.physicalSize = screenSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createHomeScreen());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 1. Verify header elements exist
      expect(find.byType(TextField), findsOneWidget); // Search bar
      expect(
        find.byWidgetPredicate((w) => w is Icon && w.icon == Icons.shopping_cart_outlined && w.size == 24),
        findsOneWidget,
      ); // Header Cart
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget); // Bell

      // Verify header position is at top
      final headerSearchPosBefore = tester.getTopLeft(find.byType(TextField));
      expect(headerSearchPosBefore.dy, greaterThanOrEqualTo(0));

      // 2. Perform vertical scroll down by 400px
      final scrollable = find.byType(CustomScrollView);
      expect(scrollable, findsOneWidget);

      await tester.drag(scrollable, const Offset(0, -400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 3. Verify sticky header elements are STILL visible at the exact same top position
      final headerSearchPosAfter = tester.getTopLeft(find.byType(TextField));
      expect(headerSearchPosAfter.dy, equals(headerSearchPosBefore.dy));
      expect(
        find.byWidgetPredicate((w) => w is Icon && w.icon == Icons.shopping_cart_outlined && w.size == 24),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

      // 4. Verify scrolling back up works cleanly
      await tester.drag(scrollable, const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final headerSearchPosReset = tester.getTopLeft(find.byType(TextField));
      expect(headerSearchPosReset.dy, equals(headerSearchPosBefore.dy));
    });
  }
}
