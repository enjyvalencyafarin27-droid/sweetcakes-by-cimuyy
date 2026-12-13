class OrderRecord {
  final int? id;
  final String code;
  final String createdAt;
  final String customer;
  final String phone;
  final String address;
  final String payment;
  final String items;
  final double total;
  final String status;

  const OrderRecord({this.id, required this.code, required this.createdAt,
    required this.customer, required this.phone, required this.address,
    required this.payment, required this.items, required this.total, this.status = 'Menunggu konfirmasi'});

  Map<String, dynamic> toMap() => {'code': code, 'createdAt': createdAt,
    'customer': customer, 'phone': phone, 'address': address, 'payment': payment,
    'items': items, 'total': total, 'status': status};

  factory OrderRecord.fromMap(Map<String, dynamic> map) => OrderRecord(
    id: map['id'] as int?, code: map['code'] as String,
    createdAt: map['createdAt'] as String, customer: map['customer'] as String,
    phone: map['phone'] as String, address: map['address'] as String,
    payment: map['payment'] as String, items: map['items'] as String,
    total: (map['total'] as num).toDouble(), status: map['status'] as String);
}
