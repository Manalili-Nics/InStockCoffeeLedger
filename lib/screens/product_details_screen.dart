import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/inventory_storage.dart';
import 'edit_product_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Product _product;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text(
          'Are you sure you want to remove "${_product.name}" (${_product.sku}) from inventory?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8E2424),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await InventoryStorage.deleteProduct(_product.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted from storage.')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: const Text('Product Specifications'),
        actions: [
          IconButton(
            tooltip: 'Edit Record',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              final updated = await Navigator.push<Product>(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProductScreen(product: _product),
                ),
              );
              if (updated != null && mounted) {
                setState(() => _product = updated);
              }
            },
          ),
          IconButton(
            tooltip: 'Delete Record',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_product.sku} • ${_product.barcode}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6D4C41),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _product.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF241512),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Chip(
                    backgroundColor: const Color(0xFF3E2723),
                    label: Text(
                      _product.stockStatus,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow('Category', _product.category),
                  const Divider(),
                  _DetailRow('Variant', _product.variant),
                  const Divider(),
                  _DetailRow('Location', _product.location),
                  const Divider(),
                  _DetailRow('On-Hand Stock', '${_product.quantity} units'),
                  const Divider(),
                  _DetailRow('Reserved Stock', '${_product.reservedQty} units'),
                  const Divider(),
                  _DetailRow(
                    'Available Stock',
                    '${_product.availableQty} units',
                  ),
                  const Divider(),
                  _DetailRow('Total Sold', '${_product.soldCount} units'),
                  const Divider(),
                  _DetailRow('Est. Supply', '~${_product.daysOfSupply} days'),
                  const Divider(),
                  _DetailRow(
                    'Min Alert Threshold',
                    '${_product.minStockLevel} units',
                  ),
                  const Divider(),
                  _DetailRow(
                    'Unit Price',
                    '₱${_product.unitPrice.toStringAsFixed(2)}',
                  ),
                  const Divider(),
                  _DetailRow(
                    'Total Stock Value',
                    '₱${_product.totalValue.toStringAsFixed(2)}',
                  ),
                  const Divider(),
                  _DetailRow('Supplier', _product.supplier),
                  const Divider(),
                  _DetailRow('Last Updated', _product.lastUpdated),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Warehouse / Storage Notes',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _product.notes,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF5D4037), fontSize: 13),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF241512),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
