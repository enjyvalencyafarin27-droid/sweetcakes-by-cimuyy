import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product; final VoidCallback onTap;
  const ProductCard({super.key, required this.product, required this.onTap});
  @override Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Expanded(child: product.imageUrl.isEmpty ? const Icon(Icons.cake, size: 54, color: Colors.pink) : Image.network(product.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.cake, size: 54, color: Colors.pink))),
    Padding(padding: const EdgeInsets.all(9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)), Text(product.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey)), Text('Rp ${product.price.toStringAsFixed(0)}', style: const TextStyle(color: Colors.pink, fontWeight: FontWeight.bold))]))
  ])));
}
