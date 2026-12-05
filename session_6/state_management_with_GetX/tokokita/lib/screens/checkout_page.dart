import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import '../models/product.dart';
import 'main_page.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        automaticallyImplyLeading: false,
      ),
      body: Obx(() {
        if (cart.items.isEmpty) {
          return const Center(child: Text('Tidak ada item untuk di-checkout.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...cart.items.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  title: Text(item.product.name),
                  subtitle: Text(
                    '${item.quantity.value} x ${formatRupiah(item.product.price)}',
                  ),
                  trailing: Text(
                    formatRupiah(item.subtotal),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total (${cart.totalItem} item)',
                    style: const TextStyle(fontSize: 16)),
                Text(
                  formatRupiah(cart.totalHarga),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  cart.kosongkanKeranjang();
                  Get.offAll(() => const MainPage());
                },
                child: const Text('Pesan Sekarang'),
              ),
            ),
          ],
        );
      }),
    );
  }
}
