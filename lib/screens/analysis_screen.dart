import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/inventory_storage.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await InventoryStorage.getProducts();
    if (mounted) {
      setState(() {
        _products = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSkus = _products.length;
    final outOfStockCount = _products
        .where((p) => p.stockStatus == 'Out of Stock')
        .length;
    final lowStockCount = _products
        .where((p) => p.stockStatus == 'Low Stock')
        .length;
    final healthyCount = _products
        .where((p) => p.stockStatus == 'In Stock')
        .length;

    final double stockoutRate = totalSkus == 0
        ? 0
        : (outOfStockCount / totalSkus) * 100;
    final double healthScore = totalSkus == 0
        ? 100
        : (healthyCount / totalSkus) * 100;
    final double monthlyIncome = _products.fold(
      0.0,
      (sum, p) => sum + p.totalSalesIncome,
    );
    final int totalSold = _products.fold(0, (sum, p) => sum + p.soldCount);

    final Map<String, double> categoryValue = {};
    for (final p in _products) {
      categoryValue[p.category] =
          (categoryValue[p.category] ?? 0) + p.totalValue;
    }
    final maxCatVal = categoryValue.values.isEmpty
        ? 1.0
        : categoryValue.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: const Text('Inventory Analysis'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3E2723), Color(0xFF6D4C41)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GENERAL INVENTORY & MONTHLY INCOME',
                        style: TextStyle(
                          color: Color(0xFFD7CCC8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₱${monthlyIncome.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$totalSold Total Sold • Stock Health: ${healthScore.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Color(0xFFEDE0D4),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        title: 'Stockout Rate',
                        value: '${stockoutRate.toStringAsFixed(1)}%',
                        subtitle: '$outOfStockCount of $totalSkus out of stock',
                        color: const Color(0xFF8E2424),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(
                        title: 'Low Stock Items',
                        value: '$lowStockCount SKUs',
                        subtitle: 'Near reorder threshold',
                        color: const Color(0xFFB26A00),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Valuation by Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF241512),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: categoryValue.entries.map((entry) {
                        final ratio = maxCatVal <= 0
                            ? 0.0
                            : (entry.value / maxCatVal).clamp(0.0, 1.0);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '₱${entry.value.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF3E2723),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 8,
                                  backgroundColor: const Color(0xFFE6DDD2),
                                  color: const Color(0xFF5D4037),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Supply & Location Breakdown',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF241512),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: _products.map((p) {
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            p.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${p.location} • Sold: ${p.soldCount} • ~${p.daysOfSupply} days supply',
                          ),
                          trailing: Text(
                            'Avail: ${p.availableQty}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3E2723),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Color(0xFF6D4C41)),
            ),
          ],
        ),
      ),
    );
  }
}
