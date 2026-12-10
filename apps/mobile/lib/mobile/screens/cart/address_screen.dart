import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _ctrl = TextEditingController();
  int _selected = -1;
  bool _fetchingLocation = false;

  final List<Map<String, String>> _savedAddresses = [
    {
      'label': 'Home',
      'icon': '🏠',
      'address': 'Chettipedu, Thandalam, Chennai - 600002',
    },
    {
      'label': 'Work',
      'icon': '🏢',
      'address': 'Anna Salai, Chennai - 600002',
    },
  ];

  @override
  void initState() {
    super.initState();
    final saved = context.read<PreferencesProvider>().activeAddress;
    _ctrl.text = saved;
    
    // Auto-fetch if no address is set yet
    if (saved == 'Select Delivery Location') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _getCurrentLocation();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String get _finalAddress =>
      _ctrl.text.trim().isNotEmpty
          ? _ctrl.text.trim()
          : (_selected >= 0 ? (_savedAddresses[_selected]['address'] ?? '') : '');

  Future<void> _getCurrentLocation() async {
    setState(() => _fetchingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied.';
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      // Reverse geocode using Native Google Maps / Apple Maps via Geocoding
      String addressStr =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      try {
        final geocoding = Geocoding();
        List<Placemark> placemarks = await geocoding.placemarkFromCoordinates(position.latitude, position.longitude);

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          addressStr = '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}';
        }
      } catch (e) {
        debugPrint("Geocoding failed: $e");
      }

      setState(() {
        _ctrl.text = addressStr;
        _selected = -1; // Unselect saved addresses
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _fetchingLocation = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Address')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saved addresses
            const Text('Saved Addresses',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),

            ...List.generate(_savedAddresses.length, (i) {
              final addr = _savedAddresses[i];
              final isSelected = _selected == i;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selected = i;
                    _ctrl.clear();
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryLight
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(addr['icon']!,
                          style: const TextStyle(fontSize: 24)),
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
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: AppTheme.primary),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Or enter a new address',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                TextButton.icon(
                  onPressed: _fetchingLocation ? null : _getCurrentLocation,
                  icon: _fetchingLocation 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Icon(Icons.my_location, size: 18),
                  label: const Text('Live Location'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: _ctrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Street, Area, City, PIN code...',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final addr = _finalAddress;
                  if (addr.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please select or enter an address')),
                    );
                    return;
                  }
                  context
                      .read<PreferencesProvider>()
                      .setActiveAddress(addr);
                  context.push(AppRoutes.payment, extra: {
                    'totalAmount':
                        GoRouterState.of(context).extra is Map
                            ? (GoRouterState.of(context)
                                        .extra
                                    as Map)['totalAmount'] ??
                                0.0
                            : 0.0,
                    'deliveryAddress': addr,
                  });
                },
                child: const Text('Continue to Payment →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
