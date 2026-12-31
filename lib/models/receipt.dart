class Receipt {
  final String id;
  final String shopName;
  final List<ReceiptItem> items;
  final double total;
  final DateTime date;
  final String? note;

  Receipt({
    required this.id,
    required this.shopName,
    required this.items,
    required this.total,
    required this.date,
    this.note,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List;
    List<ReceiptItem> items = itemsList.map((item) {
      if (item is Map) {
        return ReceiptItem.fromJson(Map<String, dynamic>.from(item));
      }
      return ReceiptItem(name: 'Item', price: 0);
    }).toList();

    return Receipt(
      id: json['id'],
      shopName: json['shopName'],
      items: items,
      total: json['total'].toDouble(),
      date: DateTime.parse(json['date']),
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopName': shopName,
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'date': date.toIso8601String(),
      'note': note,
    };
  }
}

class ReceiptItem {
  final String name;
  final double price;
  final int quantity;

  ReceiptItem({
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    return ReceiptItem(
      name: json['name'],
      price: json['price'].toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  double get totalPrice {
    return price * quantity;
  }
}
