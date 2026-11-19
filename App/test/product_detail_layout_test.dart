import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';

class ProductsNotifierMock extends ProductsNotifier {
  final List<Product> _mockList;
  ProductsNotifierMock(this._mockList);

  @override
  Future<List<Product>> build() async => _mockList;
}

void main() {
  setUpAll(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:4000\n');
  });

  final product = Product(
    id: 'test_samsung',
    name: 'Samsung Galaxy Tab A9 Plus 4G',
    description: '11.0-inch 90Hz display tablet with 64GB storage, quad speakers, and 4G LTE SIM slot.',
    price: 34000,
    oldPrice: 38000,
    image: 'https://images.unsplash.com/photo-1561154464-82e9adf32764',
    category: 'Phones & Tablets',
    subcategory: 'Tablets & iPads',
    unit: 'item',
    isAvailable: true,
    stockCount: 20,
    attributes: {
      'brand': 'Samsung',
      'model': 'Galaxy Tab A9 Plus',
      'storage': '64GB',
      'ram': '4GB',
      'condition': 'Brand New',
    },
  );

  group('ProductDetailScreen Responsive Layout Tests', () {
    final viewports = [
      const Size(360, 800),   // Compact Android
      const Size(393, 852),   // Standard Android
      const Size(412, 915),   // Tall Android (Pixel 7/8)
      const Size(472, 1024),  // User device screenshot resolution
    ];

    for (final size in viewports) {
      testWidgets('renders perfectly at ${size.width}x${size.height} with 0 blank space above image', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 36, bottom: 20);

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetPadding();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              productsProvider.overrideWith(() => ProductsNotifierMock([product])),
            ],
            child: MaterialApp(
              home: ProductDetailScreen(
                product: product,
                heroTag: 'cat_test_samsung',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Verify PageView starts at EXACT top (y=0) - NO blank space!
        final pageView = find.byType(PageView);
        expect(pageView, findsOneWidget);
        final pageViewTopLeft = tester.getTopLeft(pageView);
        expect(pageViewTopLeft.dy, equals(0.0), reason: 'PageView must start at top: 0.0 with no empty space');

        // 2. Verify Back Button sits nicely in safe area (top: 36 + 6 = 42)
        final backBtn = find.byIcon(Icons.arrow_back);
        expect(backBtn, findsOneWidget);
        final backTopLeft = tester.getTopLeft(backBtn);
        expect(backTopLeft.dy, greaterThanOrEqualTo(36.0));
        expect(backTopLeft.dy, lessThan(60.0));

        // 3. Verify Product Title is visible and NOT pushed down excessively
        final titleFinder = find.text('Samsung Galaxy Tab A9 Plus 4G');
        expect(titleFinder, findsOneWidget);
        final titleTopLeft = tester.getTopLeft(titleFinder);
        expect(titleTopLeft.dy, lessThan(size.height * 0.65),
            reason: 'Product title must be visible within top 65% of screen');

        // 4. Verify Contact Seller bottom bar is present
        expect(find.text('Contact Seller'), findsOneWidget);

        // 5. Verify no exceptions/overflows
        expect(tester.takeException(), isNull);
      });
    }
  });
}
