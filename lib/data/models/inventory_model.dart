
class InventoryItem {
  final String? id;
  final String name;
  final String description;
  final String category;
  final int quantity;
  final int minStockLevel;
  final double unitPrice;
  final String unit; // e.g., "kg", "pieces", "liters"
  final DateTime dateAdded;
  final DateTime? lastUpdated;
  final String? supplier;
  final String? location; // Storage location
  final String status; // "In Stock", "Low Stock", "Out of Stock"

  InventoryItem({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.quantity,
    required this.minStockLevel,
    required this.unitPrice,
    required this.unit,
    required this.dateAdded,
    this.lastUpdated,
    this.supplier,
    this.location,
    required this.status,
  });

  // Calculate total value
  double get totalValue => quantity * unitPrice;

  // Check if stock is low
  bool get isLowStock => quantity <= minStockLevel && quantity > 0;

  // Check if out of stock
  bool get isOutOfStock => quantity == 0;

  // Factory constructor for JSON
  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      quantity: json['quantity'] ?? 0,
      minStockLevel: json['minStockLevel'] ?? 0,
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'pieces',
      dateAdded: json['dateAdded'] != null
          ? DateTime.parse(json['dateAdded'])
          : DateTime.now(),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
      supplier: json['supplier'],
      location: json['location'],
      status: json['status'] ?? 'In Stock',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'quantity': quantity,
      'minStockLevel': minStockLevel,
      'unitPrice': unitPrice,
      'unit': unit,
      'dateAdded': dateAdded.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
      'supplier': supplier,
      'location': location,
      'status': status,
    };
  }

  // Copy with method for updates
  InventoryItem copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    int? quantity,
    int? minStockLevel,
    double? unitPrice,
    String? unit,
    DateTime? dateAdded,
    DateTime? lastUpdated,
    String? supplier,
    String? location,
    String? status,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      dateAdded: dateAdded ?? this.dateAdded,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      supplier: supplier ?? this.supplier,
      location: location ?? this.location,
      status: status ?? this.status,
    );
  }
}

class ExpenseRecord {
  final String? id;
  final String itemId;
  final String itemName;
  final String category;
  final double amount;
  final int quantity;
  final DateTime date;
  final String description;
  final String? supplier;
  final String paymentMethod; // "Cash", "Transfer", "Card"
  final String? receiptNumber;

  ExpenseRecord({
    this.id,
    required this.itemId,
    required this.itemName,
    required this.category,
    required this.amount,
    required this.quantity,
    required this.date,
    required this.description,
    this.supplier,
    required this.paymentMethod,
    this.receiptNumber,
  });

  factory ExpenseRecord.fromJson(Map<String, dynamic> json) {
    return ExpenseRecord(
      id: json['id']?.toString(),
      itemId: json['itemId'] ?? '',
      itemName: json['itemName'] ?? '',
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      description: json['description'] ?? '',
      supplier: json['supplier'],
      paymentMethod: json['paymentMethod'] ?? 'Cash',
      receiptNumber: json['receiptNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'category': category,
      'amount': amount,
      'quantity': quantity,
      'date': date.toIso8601String(),
      'description': description,
      'supplier': supplier,
      'paymentMethod': paymentMethod,
      'receiptNumber': receiptNumber,
    };
  }
}

class CategoryModel {
  final String name;
  final String description;
  final String icon;
  final int itemCount;
  final double totalValue;

  CategoryModel({
    required this.name,
    required this.description,
    required this.icon,
    this.itemCount = 0,
    this.totalValue = 0.0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'inventory',
      itemCount: json['itemCount'] ?? 0,
      totalValue: (json['totalValue'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'icon': icon,
      'itemCount': itemCount,
      'totalValue': totalValue,
    };
  }
}