import 'package:emart_seller/services/push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a tapped notification knows where it goes', () {
    expect(Push.routeFor('order|SD-261200'), 'order:SD-261200');
    expect(Push.routeFor('chat|shop_uid'), 'chat:shop_uid');
    expect(Push.routeFor(''), 'home:');
    expect(Push.routeFor('order'), 'order:');
    expect(Push.routeFor('nonsense|x'), 'home:');
  });
}
