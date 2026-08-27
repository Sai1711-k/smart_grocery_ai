import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';

class DeliveryAddressesScreen extends StatefulWidget {
  const DeliveryAddressesScreen({super.key});

  @override
  State<DeliveryAddressesScreen> createState() =>
      _DeliveryAddressesScreenState();
}

class _DeliveryAddressesScreenState
    extends State<DeliveryAddressesScreen> {
  final List<Map<String, String>> _addresses = [
    {
      'label': 'Home',
      'icon': '🏠',
      'address': 'Chettipedu, Thandalam, Chennai - 602105',
    },
    {
      'label': 'Work',
      'icon': '🏢',
      'address': 'Anna Salai, Chennai - 600002',
    },
  ];

  int _selected = 0;
  final _newCtrl = TextEditingController();

  @override
  void dispose() {
    _newCtrl.dispose();
    super.dispose();
  }

  void _addNew() {
    if (_newCtrl.text.trim().isEmpty) return;
    setState(() {
      _addresses.add({
        'label': 'Other',
        'icon': '📍',
        'address': _newCtrl.text.trim(),
      });
      _selected = _addresses.length - 1;
      _newCtrl.clear();
    });
    Navigator.pop(context); // close bottom sheet
    context
        .read<PreferencesProvider>()
        .setActiveAddress(_addresses[_selected]['address']!);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address added!')),
    );
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add New Address',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            TextField(
              controller: _newCtrl,
              maxLines: 3,
              autofocus: true,
              decoration: const InputDecoration(
                hintText:
                    'Street, Area, City, PIN...',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                  onPressed: _addNew,
                  child: const Text('Add Address')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add New',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _addresses.length,
        itemBuilder: (_, i) {
          final addr = _addresses[i];
          final sel = _selected == i;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = i);
              context
                  .read<PreferencesProvider>()
                  .setActiveAddress(addr['address']!);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel
                    ? AppTheme.primaryLight
                    : AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color:
                      sel ? AppTheme.primary : AppTheme.border,
                  width: sel ? 2 : 1,
                ),
              ),
              child: Row(children: [
                Text(addr['icon']!,
                    style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(addr['label']!,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14)),
                      const SizedBox(height: 3),
                      Text(addr['address']!,
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13)),
                    ],
                  ),
                ),
                if (sel)
                  const Icon(Icons.check_circle,
                      color: AppTheme.primary),
              ]),
            ),
          );
        },
      ),
    );
  }
}
