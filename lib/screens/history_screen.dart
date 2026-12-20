import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/order_record.dart';
import '../services/database_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<OrderRecord>> _future;

  final List<String> _statuses = [
    'Menunggu konfirmasi',
    'Diproses',
    'Siap diambil',
    'Selesai',
    'Dibatalkan',
  ];

  static const Color primary = Color(0xFFE98BAA);
  static const Color background = Color(0xFFFFF8FA);
  static const Color textColor = Color(0xFF49343C);

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    _future = DatabaseService.instance.getOrders();
  }

  void _refresh() {
    setState(_loadOrders);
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

  String _formatDate(String value) {
    try {
      final date = DateTime.parse(value).toLocal();

      const months = [
        'Jan', 'Feb', 'Mar', 'Apr',
        'Mei', 'Jun', 'Jul', 'Agu',
        'Sep', 'Okt', 'Nov', 'Des',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value;
    }
  }

  String _formatItems(String value) {
    try {
      final decoded = jsonDecode(value);

      if (decoded is List) {
        return decoded.map((item) {
          if (item is Map) {
            final name = item['name'] ?? 'Produk';
            final quantity = item['quantity'] ?? 1;
            return '$name x$quantity';
          }
          return item.toString();
        }).join('\n');
      }

      return value;
    } catch (_) {
      return value;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Diproses':
        return Colors.blue;
      case 'Siap diambil':
        return Colors.deepOrange;
      case 'Selesai':
        return Colors.green;
      case 'Dibatalkan':
        return Colors.red;
      default:
        return const Color(0xFFD18A39);
    }
  }

  Future<void> _editStatus(OrderRecord order) async {
    if (order.id == null) return;

    String selectedStatus = order.status;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text('Ubah Status Pesanan'),
              content: DropdownButtonFormField<String>(
                initialValue: _statuses.contains(selectedStatus)
                    ? selectedStatus
                    : _statuses.first,
                decoration: const InputDecoration(
                  labelText: 'Status pesanan',
                ),
                items: _statuses.map((status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || !mounted) return;

    await DatabaseService.instance.updateOrderStatus(
      order.id!,
      selectedStatus,
    );

    if (!mounted) return;

    _refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Status pesanan berhasil diubah.'),
        backgroundColor: Color(0xFFD66F91),
      ),
    );
  }

  Future<void> _deleteOrder(OrderRecord order) async {
    if (order.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Hapus Pesanan'),
          content: Text(
            'Apakah kamu yakin ingin menghapus pesanan ${order.code}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    await DatabaseService.instance.deleteOrder(order.id!);

    if (!mounted) return;

    _refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pesanan berhasil dihapus.'),
        backgroundColor: Color(0xFFD66F91),
      ),
    );
  }

  Widget _buildOrderCard(OrderRecord order) {
    final statusColor = _statusColor(order.status);

    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: primary.withValues(alpha: 0.12),
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF5DCE5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFFFE8EF),
                  child: Icon(
                    Icons.receipt_long,
                    color: Color(0xFFD66F91),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.code,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatDate(order.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 25, color: Color(0xFFF5DCE5)),
            _infoRow(Icons.person_outline, 'Pelanggan', order.customer),
            const SizedBox(height: 8),
            _infoRow(Icons.phone_outlined, 'Telepon', order.phone),
            const SizedBox(height: 8),
            _infoRow(
              Icons.location_on_outlined,
              'Alamat / Catatan',
              order.address,
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.shopping_bag_outlined,
              'Pesanan',
              _formatItems(order.items),
            ),
            const SizedBox(height: 8),
            _infoRow(Icons.payment_outlined, 'Pembayaran', order.payment),
            const Divider(height: 25, color: Color(0xFFF5DCE5)),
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
                Flexible(
                  child: Text(
                    _formatRupiah(order.total),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD66F91),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 25, color: Color(0xFFF5DCE5)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _editStatus(order),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Ubah Status'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFD66F91),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _deleteOrder(order),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFFD66F91),
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: const Color(0xFFFFE5ED),
        foregroundColor: textColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<OrderRecord>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 55,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text('Riwayat gagal dimuat.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _refresh,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data ?? <OrderRecord>[];

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 75,
                    color: Color(0xFFE9B5C7),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Belum Ada Transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Pesanan yang kamu buat akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: primary,
            onRefresh: () async {
              _refresh();
              await _future;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return _buildOrderCard(orders[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
