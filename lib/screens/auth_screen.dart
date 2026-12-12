import 'package:flutter/material.dart';
import '../services/inventory_storage.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController(
    text: 'manager@coffeeledger.ph',
  );
  final _passwordController = TextEditingController(text: '123');
  String _selectedRole = 'Manager';
  bool _isSubmitting = false;

  final List<String> _roles = ['Owner', 'Manager', 'Staff'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isLogin) {
      final users = await InventoryStorage.getRegisteredUsers();
      SessionUser? matched;
      for (final u in users) {
        if (u.email.toLowerCase() == email.toLowerCase() &&
            u.password == password) {
          matched = u;
          break;
        }
      }

      if (matched == null) {
        if (mounted) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid login. Try owner@coffeeledger.ph / 123'),
              backgroundColor: Color(0xFF8E2424),
            ),
          );
        }
        return;
      }

      await InventoryStorage.setCurrentUser(
        name: matched.name,
        email: matched.email,
        role: matched.role,
        password: matched.password,
      );
    } else {
      final created = await InventoryStorage.registerUser(
        name: _nameController.text,
        email: email,
        password: password,
        role: _selectedRole,
      );
      if (!created && mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An account with that email already exists.'),
            backgroundColor: Color(0xFF8E2424),
          ),
        );
        return;
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: Text(_isLogin ? 'Authorized Sign In' : 'Create Account'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3ECE2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFD7C7B8)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF3E2723),
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Protected access for Owners, Managers, and trusted Staff.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF3E2723)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Log In')),
                    selected: _isLogin,
                    selectedColor: const Color(0xFF3E2723),
                    labelStyle: TextStyle(
                      color: _isLogin ? Colors.white : const Color(0xFF3E2723),
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _isLogin = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Sign Up')),
                    selected: !_isLogin,
                    selectedColor: const Color(0xFF3E2723),
                    labelStyle: TextStyle(
                      color: !_isLogin ? Colors.white : const Color(0xFF3E2723),
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _isLogin = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_isLogin) ...[
              TextFormField(
                controller: _nameController,
                decoration: _dec('Full Name *', Icons.person_outline),
                validator: (v) => (!_isLogin && (v == null || v.trim().isEmpty))
                    ? 'Enter full name'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: _dec('Role *', Icons.badge_outlined),
                items: _roles
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRole = val);
                },
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailController,
              decoration: _dec('Email Address *', Icons.email_outlined),
              validator: (v) => (v == null || !v.contains('@'))
                  ? 'Enter a valid email'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: _dec('Password *', Icons.lock_outline),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Password is required' : null,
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
              onPressed: _isSubmitting ? null : _submit,
              child: Text(
                _isLogin ? 'Sign In' : 'Sign Up & Enter',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () async {
                await InventoryStorage.setCurrentUser(
                  name: 'Authorized Manager',
                  email: 'manager@coffeeledger.ph',
                  role: 'Manager',
                );
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                }
              },
              child: const Text('Quick Continue as Manager'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF6D4C41)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
