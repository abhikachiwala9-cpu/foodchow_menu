import 'package:flutter_test/flutter_test.dart';


import '../lib/main.dart';

void main() {
  test('total follows add, decrease and remove', () {
    final cart = Cart();
    cart.add(dishes[0]); // 180
    cart.add(dishes[0]); // 180
    cart.add(dishes[5]); // 40
    expect(cart.total, 400);
    cart.decrease(dishes[0]);
    expect(cart.total, 220);
    cart.remove(dishes[5]);
    expect(cart.total, 180);
  });
}
