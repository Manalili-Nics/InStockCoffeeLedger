import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teamRoles = [
      {'role': '1. Project Leader', 'member': 'Boa M. De Leon'},
      {'role': '2. UI/UX Designer', 'member': 'Robin M. De Leon'},
      {'role': '3. Frontend Developer', 'member': 'Franky'},
      {'role': '4. Navigation Developer', 'member': 'Chopper'},
      {'role': '5. Backend / Data Developer', 'member': 'Ussop'},
      {'role': '6. Functionality & Testing', 'member': 'Sanji'},
      {'role': '7. Documentation & QA', 'member': 'Zoro'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        title: const Text('About In Stock Coffee Ledger'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Inventory Management Application',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Developed as a Laboratory Final Project in Flutter Mobile Application Development. In Stock Coffee Ledger enables businesses to monitor product quantities, track stock valuation, receive low-stock alerts, and manage records locally using SharedPreferences.',
                    style: TextStyle(fontSize: 13, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Development Team & Responsibilities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF241512),
            ),
          ),
          const SizedBox(height: 8),
          ...teamRoles.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF3E2723),
                  child: Icon(Icons.person, color: Colors.white, size: 18),
                ),
                title: Text(
                  item['role']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  item['member']!,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
