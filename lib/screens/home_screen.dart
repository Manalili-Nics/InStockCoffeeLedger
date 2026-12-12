import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/inventory_storage.dart';
import 'inventory_list_screen.dart';
import 'add_product_screen.dart';
import 'about_screen.dart';
import 'product_details_screen.dart';
import 'analysis_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _products = [];
  SessionUser? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final items = await InventoryStorage.getProducts();
    final user = await InventoryStorage.getCurrentUser();
    if (mounted) {
      setState(() {
        _products = items;
        _currentUser = user;
        _isLoading = false;
      });
    }
  }

  int get _totalProducts => _products.length;

  int get _productCategories => _products.map((p) => p.category).toSet().length;

  int get _totalSold => _products.fold(0, (sum, item) => sum + item.soldCount);

  double get _monthlyIncome =>
      _products.fold(0.0, (sum, item) => sum + item.totalSalesIncome);

  double get _totalValuation =>
      _products.fold(0.0, (sum, item) => sum + item.totalValue);

  int get _onHandQty => _products.fold(0, (sum, item) => sum + item.quantity);

  int get _reservedQty =>
      _products.fold(0, (sum, item) => sum + item.reservedQty);

  int get _availableQty =>
      _products.fold(0, (sum, item) => sum + item.availableQty);

  List<Product> get _attentionItems => _products
      .where(
        (p) => p.stockStatus == 'Low Stock' || p.stockStatus == 'Out of Stock',
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final role = _currentUser?.role ?? 'Guest';

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'In Stock Coffee Ledger Dashboard',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            Text(
              'Role: $role • Audited Today',
              style: const TextStyle(fontSize: 11, color: Color(0xFFD7CCC8)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Login / Sign Up',
            icon: const Icon(Icons.login_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              );
              _loadData();
            },
          ),
          IconButton(
            tooltip: 'About & Team',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MONTHLY INCOME',
                          style: TextStyle(
                            color: Color(0xFFD7CCC8),
                            fontSize: 11,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '₱${_monthlyIncome.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stock Value: ₱${_totalValuation.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Color(0xFFEDE0D4),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'Store & Warehouse',
                              style: const TextStyle(
                                color: Color(0xFFEDE0D4),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _StatCard(
                        label: 'Total Products',
                        value: '$_totalProducts',
                        icon: Icons.inventory_2_outlined,
                        accentColor: const Color(0xFF3E2723),
                      ),
                      _StatCard(
                        label: 'Product Categories',
                        value: '$_productCategories',
                        icon: Icons.category_outlined,
                        accentColor: const Color(0xFF6D4C41),
                      ),
                      _StatCard(
                        label: 'Total Sold',
                        value: '$_totalSold',
                        icon: Icons.point_of_sale_rounded,
                        accentColor: const Color(0xFF2E5A36),
                      ),
                      _StatCard(
                        label: 'Low / Out',
                        value: '${_attentionItems.length}',
                        icon: Icons.warning_amber_rounded,
                        accentColor: const Color(0xFFB26A00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniMetric('On-Hand', '$_onHandQty'),
                          _MiniMetric('Reserved', '$_reservedQty'),
                          _MiniMetric('Available', '$_availableQty'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3E2723),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.list_alt_rounded),
                          label: const Text('Manage Stock'),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const InventoryListScreen(),
                              ),
                            );
                            _loadData();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6D4C41),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.analytics_outlined),
                          label: const Text('Analysis'),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AnalysisScreen(),
                              ),
                            );
                            _loadData();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF3E2723),
                      side: const BorderSide(
                        color: Color(0xFF6D4C41),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_box_outlined),
                    label: const Text('Add Product'),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddProductScreen(),
                        ),
                      );
                      _loadData();
                    },
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Restock Alerts',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF241512),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InventoryListScreen(),
                            ),
                          );
                          _loadData();
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  if (_attentionItems.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF2E5A36),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'All inventory items are adequately stocked.',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._attentionItems.map(
                      (item) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.availableQty == 0
                                ? const Color(0xFFFDECEA)
                                : const Color(0xFFFFF4E5),
                            child: Icon(
                              Icons.inventory_rounded,
                              color: item.availableQty == 0
                                  ? const Color(0xFF8E2424)
                                  : const Color(0xFFB26A00),
                            ),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${item.sku} • Avail: ${item.availableQty} / Stock:${item.quantity}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsScreen(product: item),
                              ),
                            );
                            _loadData();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  const _MiniMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3E2723),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6D4C41)),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF241512),
                  ),
                ),
                Icon(icon, color: accentColor, size: 20),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
            ),
          ],
        ),
      ),
    );
  }
}
