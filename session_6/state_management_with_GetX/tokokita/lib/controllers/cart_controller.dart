import 'package:get/get.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  final RxInt quantity;

  CartItem(this.product, {int quantity = 1}) : quantity = quantity.obs;

  double get subtotal => product.price * quantity.value;
}

class CartController extends GetxController {
  final RxList<CartItem> items = <CartItem>[].obs;

  int get totalItem =>
      items.fold(0, (total, item) => total + item.quantity.value);

  double get totalHarga =>
      items.fold(0, (total, item) => total + item.subtotal);

  void addToCart(Product product, {int jumlah = 1}) {
    if (product.stock <= 0) return;

    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      items.add(CartItem(product, quantity: jumlah.clamp(1, product.stock)));
      return;
    }
    final item = items[index];
    item.quantity.value =
        (item.quantity.value + jumlah).clamp(1, product.stock);
  }

  void removeFromCart(Product product) {
    items.removeWhere((item) => item.product.id == product.id);
  }

  void tambahQuantity(CartItem item) {
    if (item.quantity.value < item.product.stock) {
      item.quantity.value++;
    }
  }

  void kurangQuantity(CartItem item) {
    if (item.quantity.value > 1) {
      item.quantity.value--;
    }
  }

  void kosongkanKeranjang() {
    items.clear();
  }
}
