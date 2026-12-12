import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class SessionUser {
  final String name;
  final String email;
  final String password;
  final String role;

  const SessionUser({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'password': password, 'role': role};
  }

  factory SessionUser.fromJson(Map<String, dynamic> json) {
    return SessionUser(
      name: (json['name'] ?? 'Authorized User').toString(),
      email: (json['email'] ?? '').toString(),
      password: (json['password'] ?? '').toString(),
      role: (json['role'] ?? 'Manager').toString(),
    );
  }
}

class InventoryStorage {
  static const String _storageKey = 'stockledger_inventory_v1';
  static const String _authKey = 'stockledger_auth_session_v1';
  static const String _usersKey = 'stockledger_users_v1';

  static Future<List<Product>> getProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_storageKey);

    if (rawData == null) {
      final initialProducts = _defaultSeedProducts();
      await saveAllProducts(initialProducts);
      return initialProducts;
    }

    final List<dynamic> decoded = jsonDecode(rawData) as List<dynamic>;
    return decoded
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  static Future<void> saveAllProducts(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  static Future<void> addProduct(Product product) async {
    final products = await getProducts();
    products.insert(0, product);
    await saveAllProducts(products);
  }

  static Future<void> updateProduct(Product updated) async {
    final products = await getProducts();
    final index = products.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      products[index] = updated;
      await saveAllProducts(products);
    }
  }

  static Future<void> deleteProduct(String id) async {
    final products = await getProducts();
    products.removeWhere((p) => p.id == id);
    await saveAllProducts(products);
  }

  static Future<SessionUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_authKey);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    return SessionUser.fromJson(map);
  }

  static Future<void> setCurrentUser({
    required String name,
    required String email,
    required String role,
    String password = '123',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final user = SessionUser(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    await prefs.setString(_authKey, jsonEncode(user.toJson()));
  }

  static Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authKey);
  }

  static Future<List<SessionUser>> getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    final defaults = <SessionUser>[
      const SessionUser(
        name: 'Store Owner',
        email: 'owner@coffeeledger.ph',
        password: '123',
        role: 'Owner',
      ),
      const SessionUser(
        name: 'Inventory Manager',
        email: 'manager@coffeeledger.ph',
        password: '123',
        role: 'Manager',
      ),
    ];

    if (raw == null) {
      await prefs.setString(
        _usersKey,
        jsonEncode(defaults.map((u) => u.toJson()).toList()),
      );
      return defaults;
    }

    final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
    return list
        .map(
          (item) =>
              SessionUser.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getRegisteredUsers();
    final exists = users.any(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (exists) return false;

    final newUser = SessionUser(
      name: name.trim(),
      email: email.trim(),
      password: password,
      role: role,
    );
    users.add(newUser);
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
    await setCurrentUser(
      name: newUser.name,
      email: newUser.email,
      role: newUser.role,
      password: newUser.password,
    );
    return true;
  }

  static List<Product> _defaultSeedProducts() {
    return [
      Product(
        id: '101',
        sku: 'SKU-1001',
        barcode: '4801000001001',
        name: 'Arabica Roasted Beans (1kg)',
        variant: 'Medium Roast • Whole Bean',
        category: 'Beverages & Cafe',
        location: 'Main Store',
        quantity: 24,
        reservedQty: 4,
        soldCount: 68,
        minStockLevel: 8,
        unitPrice: 650.00,
        supplier: 'Highland Roasters Co.',
        notes: 'Keep sealed in cool dry storage shelf A1.',
        lastUpdated: '2026-12-07',
      ),
      Product(
        id: '102',
        sku: 'SKU-1002',
        barcode: '4801000001002',
        name: 'Kraft Paper Takeout Cups (50pcs)',
        variant: '12oz Double-Wall',
        category: 'Packaging',
        location: 'Warehouse',
        quantity: 5,
        reservedQty: 2,
        soldCount: 112,
        minStockLevel: 10,
        unitPrice: 185.00,
        supplier: 'EcoPack Supplies',
        notes: 'Double-wall 12oz cups; reorder threshold 10 packs.',
        lastUpdated: '2026-12-07',
      ),
      Product(
        id: '103',
        sku: 'SKU-1003',
        barcode: '4801000001003',
        name: 'Thermal Receipt Paper Rolls',
        variant: '80mm x 80mm',
        category: 'Office Supplies',
        location: 'Main Store',
        quantity: 0,
        reservedQty: 0,
        soldCount: 54,
        minStockLevel: 6,
        unitPrice: 95.00,
        supplier: 'Metro POS Trading',
        notes: '80mm x 80mm POS rolls.',
        lastUpdated: '2026-12-06',
      ),
      Product(
        id: '104',
        sku: 'SKU-1004',
        barcode: '4801000001004',
        name: 'Stainless Barista Pitcher 600ml',
        variant: 'Brushed Steel',
        category: 'Equipment',
        location: 'Warehouse',
        quantity: 12,
        reservedQty: 1,
        soldCount: 19,
        minStockLevel: 4,
        unitPrice: 420.00,
        supplier: 'BrewCraft PH',
        notes: 'Heavy-gauge food-grade steel.',
        lastUpdated: '2026-12-05',
      ),
    ];
  }
}
