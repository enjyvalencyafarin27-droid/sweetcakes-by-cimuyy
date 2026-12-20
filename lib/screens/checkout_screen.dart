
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

  static const Color primary = Color(0xFFE98BAA);
  static const Color background = Color(0xFFFFF8FA);
  static const Color textColor = Color(0xFF49343C);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  String _formatRupiah(double price) {
    final digits = price.toStringAsFixed(0);
    final result = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        result.write('.');
      }
      result.write(digits[i]);
    }

    return 'Rp ${result.toString()}';
  }

  Future<void> _checkout() async {
    if (_saving) return;

    if (!_form.currentState!.validate()) return;

    final cart = context.read<CartProvider>();

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang belanja masih kosong.'),
        ),
      );
      return;
    }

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
          backgroundColor: Color(0xFFD66F91),
          behavior: SnackBarBehavior.floating,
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
            backgroundColor: Colors.redAccent,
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

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFF5DCE5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFF5DCE5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: const Color(0xFFFFE5ED),
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _sectionTitle(
              'Ringkasan Pesanan',
              Icons.shopping_bag_outlined,
            ),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFF5DCE5),
                ),
              ),
              child: Column(
                children: [
                  ...cart.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.name} x${item.quantity}',
                              style: const TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            _formatRupiah(
                              item.product.price * item.quantity,
                            ),
                            style: const TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(color: Color(0xFFF5DCE5)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Text(
                        _formatRupiah(cart.total),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD66F91),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Data Pemesan',
              Icons.person_outline,
            ),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(
                'Nama Pemesan',
                Icons.person,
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
              decoration: _inputDecoration(
                'Nomor HP / WhatsApp',
                Icons.phone,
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
              decoration: _inputDecoration(
                'Alamat / Catatan / Jadwal',
                Icons.location_on,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Alamat atau catatan wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Metode Pembayaran',
              Icons.payment,
            ),
            DropdownButtonFormField<String>(
              initialValue: _payment,
              decoration: _inputDecoration(
                'Pilih Pembayaran',
                Icons.account_balance_wallet,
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
              onChanged: _saving
                  ? null
                  : (v) {
                      setState(() {
                        _payment = v ?? 'Transfer bank';
                      });
                    },
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFECC5D2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _saving ? null : _checkout,
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  _saving ? 'Menyimpan Pesanan...' : 'Kirim Pesanan',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Center(
              child: Text(
                'Terima kasih telah memesan di Sweetcakes by Cimuyy ♡',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFAD8291),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
