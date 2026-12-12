import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/inventory_storage.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _skuController;
  late TextEditingController _barcodeController;
  late TextEditingController _nameController;
  late TextEditingController _variantController;
  late TextEditingController _qtyController;
  late TextEditingController _reservedController;
  late TextEditingController _soldController;
  late TextEditingController _minStockController;
  late TextEditingController _priceController;
  late TextEditingController _supplierController;
  late TextEditingController _notesController;
  late String _category;
  late String _location;

  final List<String> _categories = [
    'Beverages & Cafe',
    'Packaging',
    'Office Supplies',
    'Equipment',
    'General',
  ];

  final List<String> _locations = ['Main Store', 'Warehouse'];

  @override
  void initState() {
    super.initState();
    _skuController = TextEditingController(text: widget.product.sku);
    _barcodeController = TextEditingController(text: widget.product.barcode);
    _nameController = TextEditingController(text: widget.product.name);
    _variantController = TextEditingController(text: widget.product.variant);
    _qtyController = TextEditingController(
      text: widget.product.quantity.toString(),
    );
    _reservedController = TextEditingController(
      text: widget.product.reservedQty.toString(),
    );
    _soldController = TextEditingController(
      text: widget.product.soldCount.toString(),
    );
    _minStockController = TextEditingController(
      text: widget.product.minStockLevel.toString(),
    );
    _priceController = TextEditingController(
      text: widget.product.unitPrice.toStringAsFixed(2),
    );
    _supplierController = TextEditingController(text: widget.product.supplier);
    _notesController = TextEditingController(text: widget.product.notes);
    _category = _categories.contains(widget.product.category)
        ? widget.product.category
        : 'General';
    _location = _locations.contains(widget.product.location)
        ? widget.product.location
        : 'Main Store';
  }

  @override
  void dispose() {
    _skuController.dispose();
    _barcodeController.dispose();
    _nameController.dispose();
    _variantController.dispose();
    _qtyController.dispose();
    _reservedController.dispose();
    _soldController.dispose();
    _minStockController.dispose();
    _priceController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.product.copyWith(
      sku: _skuController.text.trim().toUpperCase(),
      barcode: _barcodeController.text.trim(),
      name: _nameController.text.trim(),
      variant: _variantController.text.trim(),
      category: _category,
      location: _location,
      quantity: int.parse(_qtyController.text.trim()),
      reservedQty: int.parse(_reservedController.text.trim()),
      soldCount: int.parse(_soldController.text.trim()),
      minStockLevel: int.parse(_minStockController.text.trim()),
      unitPrice: double.parse(_priceController.text.trim()),
      supplier: _supplierController.text.trim(),
      notes: _notesController.text.trim(),
      lastUpdated: DateTime.now().toIso8601String().split('T').first,
    );

    await InventoryStorage.updateProduct(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product record updated.'),
          backgroundColor: Color(0xFF3E2723),
        ),
      );
      Navigator.pop(context, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: const Text('Edit Product Record'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skuController,
                    decoration: _dec('Product SKU / Code *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'SKU required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    decoration: _dec('Barcode'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: _dec('Product Name *'),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Product name is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _variantController,
              decoration: _dec('Variant / Size'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: _dec('Category *'),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _location,
              decoration: _dec('Location *'),
              items: _locations
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _location = val);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    decoration: _dec('On-Hand Qty *'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid qty';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _reservedController,
                    keyboardType: TextInputType.number,
                    decoration: _dec('Reserved *'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _soldController,
                    keyboardType: TextInputType.number,
                    decoration: _dec('Units Sold *'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _minStockController,
                    keyboardType: TextInputType.number,
                    decoration: _dec('Min Alert Level *'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid number';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _dec('Unit Price (₱) *'),
              validator: (v) {
                final p = double.tryParse(v ?? '');
                if (p == null || p <= 0) return 'Enter valid price';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _supplierController,
              decoration: _dec('Supplier Name *'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Supplier is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: _dec('Storage Notes'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E2723),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _updateProduct,
              child: const Text(
                'Update Record',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
