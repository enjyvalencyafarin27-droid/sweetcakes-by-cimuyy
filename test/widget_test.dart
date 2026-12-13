import 'package:flutter_test/flutter_test.dart';
import 'package:sweetcakes_order/models/product.dart';

void main() {
  test('Product parses REST JSON and converts back to JSON', () {
    final product = Product.fromJson({'id': 7, 'title': 'Demo Cake', 'category': 'cake', 'price': 65, 'description': 'Test', 'thumbnail': 'https://example.com/cake.png'});
    expect(product.name, 'Demo Cake');
    expect(product.price, 65.0);
    expect(product.toJson()['title'], 'Demo Cake');
  });
}
