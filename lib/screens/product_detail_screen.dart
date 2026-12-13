import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product; const ProductDetailScreen({super.key, required this.product});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Detail Produk')), body: ListView(padding: const EdgeInsets.all(18), children: [
    ClipRRect(borderRadius: BorderRadius.circular(18), child: AspectRatio(aspectRatio: 1, child: Image.network(product.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.cake, size: 100, color: Colors.pink)))),
    const SizedBox(height: 18), Text(product.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), Text(product.category, style: const TextStyle(color: Colors.grey)),
    const SizedBox(height: 8), Text('Rp ${product.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, color: Colors.pink, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Text(product.description),
    const SizedBox(height: 24), FilledButton.icon(onPressed: () { context.read<CartProvider>().add(product); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk ditambahkan ke keranjang'))); }, icon: const Icon(Icons.add_shopping_cart), label: const Text('Tambah ke Keranjang'))
  ]));
}
