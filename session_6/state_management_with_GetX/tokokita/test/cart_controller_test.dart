import 'package:flutter_test/flutter_test.dart';
import 'package:tokokita/controllers/cart_controller.dart';
import 'package:tokokita/models/product.dart';

void main() {
  final laptop = dummyProducts.firstWhere((p) => p.id == 'P1'); // stok 10
  final sepatu = dummyProducts.firstWhere((p) => p.id == 'P4'); // stok 0

  test('addToCart, quantity, totalHarga, removeFromCart', () {
    final cart = CartController();

    cart.addToCart(laptop, jumlah: 2);
    expect(cart.totalItem, 2);
    expect(cart.totalHarga, laptop.price * 2);

    cart.addToCart(laptop, jumlah: 1);
    expect(cart.items.length, 1, reason: 'produk sama digabung');
    expect(cart.totalItem, 3);

    cart.tambahQuantity(cart.items.first);
    expect(cart.items.first.quantity.value, 4);

    cart.kurangQuantity(cart.items.first);
    expect(cart.items.first.quantity.value, 3);

    cart.addToCart(sepatu);
    expect(cart.totalItem, 3, reason: 'stok 0 tidak menambah item');

    cart.removeFromCart(laptop);
    expect(cart.items.isEmpty, true);
    expect(cart.totalHarga, 0);

    cart.kosongkanKeranjang();
    expect(cart.totalItem, 0);
  });

  test('quantity berhenti di batas stok', () {
    final cart = CartController();
    cart.addToCart(laptop, jumlah: 99);
    expect(cart.items.first.quantity.value, laptop.stock);

    for (var i = 0; i < 5; i++) {
      cart.tambahQuantity(cart.items.first);
    }
    expect(cart.items.first.quantity.value, laptop.stock);
  });
}
