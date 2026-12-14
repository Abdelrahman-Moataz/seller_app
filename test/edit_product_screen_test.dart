import 'package:emart_seller/views/product_screen/edit_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the edit screen shows what the product costs and how many are left',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: EditProductScreen(product: <String, dynamic>{
        '_id': 'p1',
        'p_name': 'Samsung SSD',
        'p_price': '1200',
        'p_quantity': '5',
        'p_colors': <int>[0xFF000000, 0xFFFFFFFF],
      }),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Samsung SSD'), findsOneWidget);
    expect(find.text('1200'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    // Two of the palette swatches start selected.
    expect(find.byIcon(Icons.check), findsNWidgets(2));
  });
}
