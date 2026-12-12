import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/inventory_storage.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _nameController = TextEditingController();
  final _variantController = TextEditingController(text: 'Standard');
  final _qtyController = TextEditingController();
  final _reservedController = TextEditingController(text: '0');
  final _soldController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '5');
  final _priceController = TextEditingController();
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();

  String _category = 'Beverages & Cafe';
  String _location = 'Main Store';

  final List<String> _categories = [
    'Beverages & Cafe',
    'Packaging',
    'Office Supplies',
    'Equipment',
    'General',
  ];

  final List<String> _locations = ['Main Store', 'Warehouse'];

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

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final rawSku = _skuController.text.trim().toUpperCase();
    final finalSku = rawSku.isEmpty
        ? 'SKU-${nowMs.toString().substring(7)}'
        : rawSku;

    final newProduct = Product(
      id: nowMs.toString(),
      sku: finalSku,
      barcode: _barcodeController.text.trim().isEmpty
          ? '480${nowMs.toString().substring(3)}'
          : _barcodeController.text.trim(),
      name: _nameController.text.trim(),
      variant: _variantController.text.trim().isEmpty
          ? 'Standard'
          : _variantController.text.trim(),
      category: _category,
      location: _location,
      quantity: int.parse(_qtyController.text.trim()),
      reservedQty: int.parse(_reservedController.text.trim()),
      soldCount: int.parse(_soldController.text.trim()),
      minStockLevel: int.parse(_minStockController.text.trim()),
      unitPrice: double.parse(_priceController.text.trim()),
      supplier: _supplierController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? 'No additional notes.'
          : _notesController.text.trim(),
      lastUpdated: DateTime.now().toIso8601String().split('T').first,
    );

    await InventoryStorage.addProduct(newProduct);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added to inventory successfully.'),
          backgroundColor: Color(0xFF2E5A36),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: const Text('Add New Product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _skuController,
                    label: 'SKU (Auto if blank)',
                    hint: 'e.g., SKU-1005',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _barcodeController,
                    label: 'Barcode',
                    hint: '4801000001005',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _nameController,
              label: 'Product Name *',
              hint: 'e.g., Caramel Syrup 750ml',
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Enter a valid product name'
                  : null,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _variantController,
              label: 'Variant / Size',
              hint: 'e.g., 750ml Bottle',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: _inputDecoration('Category *'),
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
              decoration: _inputDecoration('Location *'),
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
                  child: _buildTextField(
                    controller: _qtyController,
                    label: 'On-Hand Qty *',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid qty';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _reservedController,
                    label: 'Reserved *',
                    hint: '0',
                    keyboardType: TextInputType.number,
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
                  child: _buildTextField(
                    controller: _soldController,
                    label: 'Units Sold *',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _minStockController,
                    label: 'Min Alert Level *',
                    hint: '5',
                    keyboardType: TextInputType.number,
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
            _buildTextField(
              controller: _priceController,
              label: 'Unit Price (₱) *',
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final p = double.tryParse(v ?? '');
                if (p == null || p <= 0) return 'Enter price greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _supplierController,
              label: 'Supplier Name *',
              hint: 'e.g., Manila Beverage Corp.',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Supplier is required'
                  : null,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _notesController,
              label: 'Storage Notes (Optional)',
              hint: 'Shelf location, expiry reminders, etc.',
              maxLines: 3,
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
              onPressed: _saveProduct,
              child: const Text(
                'Save Product Record',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, [String? hint]) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: _inputDecoration(label, hint),
    );
  }
}
