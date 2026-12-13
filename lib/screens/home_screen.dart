import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'history_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget { const HomeScreen({super.key}); @override State<HomeScreen> createState() => _HomeScreenState(); }
class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _future; final _search = TextEditingController(); String _query = '';
  @override void initState() { super.initState(); _future = ApiService().fetchProducts(); }
  void _retry() => setState(() => _future = ApiService().fetchProducts());
  @override void dispose() { _search.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sweetcakes Order'), actions: [
      Consumer<CartProvider>(builder: (_, cart, __) => Stack(alignment: Alignment.topRight, children: [IconButton(icon: const Icon(Icons.shopping_bag_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))), if (cart.itemCount > 0) CircleAvatar(radius: 9, backgroundColor: Colors.pink, child: Text('${cart.itemCount}', style: const TextStyle(fontSize: 10, color: Colors.white)))])),
      IconButton(tooltip: 'Riwayat', icon: const Icon(Icons.receipt_long), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
      IconButton(tooltip: 'Logout', icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
    ]),
    body: Column(children: [Container(width: double.infinity, padding: const EdgeInsets.all(18), color: const Color(0xFFFFE5ED), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Baked with love ♡', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), Text('Sweet treats for your special moments')])) ,
      Padding(padding: const EdgeInsets.all(12), child: TextField(controller: _search, onChanged: (v) => setState(() => _query = v.toLowerCase()), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari produk...'))),
      Expanded(child: FutureBuilder<List<Product>>(future: _future, builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.wifi_off, size: 48), const Text('Katalog belum dapat dimuat. Periksa koneksi internet.'), const SizedBox(height: 12), OutlinedButton(onPressed: _retry, child: const Text('Coba Lagi'))])));
        final products = (snapshot.data ?? []).where((p) => p.name.toLowerCase().contains(_query) || p.category.toLowerCase().contains(_query)).toList();
        if (products.isEmpty) return const Center(child: Text('Produk tidak ditemukan.'));
        return GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .68, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: products.length, itemBuilder: (_, i) => ProductCard(product: products[i], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: products[i])))));
      }))
    ]),
  );
}
