class Product {
  final String id;
  final String sku;
  final String barcode;
  final String name;
  final String variant;
  final String category;
  final String location;
  final int quantity;
  final int reservedQty;
  final int soldCount;
  final int minStockLevel;
  final double unitPrice;
  final String supplier;
  final String notes;
  final String lastUpdated;

  Product({
    required this.id,
    required this.sku,
    this.barcode = '480000000000',
    required this.name,
    this.variant = 'Standard',
    required this.category,
    this.location = 'Main Store',
    required this.quantity,
    this.reservedQty = 0,
    this.soldCount = 0,
    required this.minStockLevel,
    required this.unitPrice,
    required this.supplier,
    required this.notes,
    required this.lastUpdated,
  });

  int get availableQty => (quantity - reservedQty).clamp(0, 999999);

  double get totalValue => quantity * unitPrice;

  double get totalSalesIncome => soldCount * unitPrice;

  int get daysOfSupply {
    final avgDailyDemand = soldCount > 0
        ? (soldCount / 30).clamp(0.5, 50.0)
        : 2.0;
    return (availableQty / avgDailyDemand).round();
  }

  String get stockStatus {
    if (availableQty <= 0 || quantity <= 0) return 'Out of Stock';
    if (availableQty <= minStockLevel) return 'Low Stock';
    return 'In Stock';
  }

  Product copyWith({
    String? id,
    String? sku,
    String? barcode,
    String? name,
    String? variant,
    String? category,
    String? location,
    int? quantity,
    int? reservedQty,
    int? soldCount,
    int? minStockLevel,
    double? unitPrice,
    String? supplier,
    String? notes,
    String? lastUpdated,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      variant: variant ?? this.variant,
      category: category ?? this.category,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      reservedQty: reservedQty ?? this.reservedQty,
      soldCount: soldCount ?? this.soldCount,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      unitPrice: unitPrice ?? this.unitPrice,
      supplier: supplier ?? this.supplier,
      notes: notes ?? this.notes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'barcode': barcode,
      'name': name,
      'variant': variant,
      'category': category,
      'location': location,
      'quantity': quantity,
      'reservedQty': reservedQty,
      'soldCount': soldCount,
      'minStockLevel': minStockLevel,
      'unitPrice': unitPrice,
      'supplier': supplier,
      'notes': notes,
      'lastUpdated': lastUpdated,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      sku: json['sku'] as String,
      barcode: (json['barcode'] as String?) ?? '480000000000',
      name: json['name'] as String,
      variant: (json['variant'] as String?) ?? 'Standard',
      category: json['category'] as String,
      location: (json['location'] as String?) ?? 'Main Store',
      quantity: json['quantity'] as int,
      reservedQty: (json['reservedQty'] as int?) ?? 0,
      soldCount: (json['soldCount'] as int?) ?? 0,
      minStockLevel: json['minStockLevel'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      supplier: json['supplier'] as String,
      notes: json['notes'] as String,
      lastUpdated: json['lastUpdated'] as String,
    );
  }
}
