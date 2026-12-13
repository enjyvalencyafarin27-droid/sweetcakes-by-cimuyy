
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_record.dart';
import '../providers/cart_provider.dart';
import '../services/database_service.dart';
import 'history_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  String _payment = 'Transfer bank';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    if (!_form.currentState!.validate()) return;

    final cart = context.read<CartProvider>();

    if (cart.items.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
    });

    final now = DateTime.now();
    final code = 'SC${now.millisecondsSinceEpoch}';

    try {
      await DatabaseService.instance.insertOrder(
        OrderRecord(
          code: code,
          createdAt: now.toIso8601String(),
          customer: _name.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          payment: _payment,
          items: jsonEncode(
            cart.items.map((e) {
              return {
                'name': e.product.name,
                'quantity': e.quantity,
                'price': e.product.price,
              };
            }).toList(),
          ),
          total: cart.total,
        ),
      );

      cart.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil disimpan.'),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HistoryScreen(),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan gagal disimpan. Coba lagi.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama Pemesan',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP / WhatsApp',
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';

                return RegExp(r'^\d{10,13}$').hasMatch(value)
                    ? null
                    : 'Masukkan 10-13 angka';
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _address,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alamat / Catatan / Jadwal',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Alamat atau catatan wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _payment,
              decoration: const InputDecoration(
                labelText: 'Metode Pembayaran',
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Transfer bank',
                  child: Text('Transfer bank'),
                ),
                DropdownMenuItem(
                  value: 'COD',
                  child: Text('COD'),
                ),
                DropdownMenuItem(
                  value: 'E-Wallet',
                  child: Text('E-Wallet'),
                ),
              ],
              onChanged: (v) {
                setState(() {
                  _payment = v ?? 'Transfer bank';
                });
              },
            ),

            const SizedBox(height: 22),

            FilledButton(
              onPressed: _saving ? null : _checkout,
              child: _saving
                  ? const CircularProgressIndicator()
                  : const Text('Kirim Pesanan'),
            ),
          ],
        ),
      ),
    );
  }
}
