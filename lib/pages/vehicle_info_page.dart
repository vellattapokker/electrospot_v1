import 'package:flutter/material.dart';
import 'home_page.dart';
import '../config/theme.dart';

class VehicleInfoPage extends StatefulWidget {
  const VehicleInfoPage({super.key});

  @override
  State<VehicleInfoPage> createState() => _VehicleInfoPageState();
}

class _VehicleInfoPageState extends State<VehicleInfoPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedBrand;
  String? _selectedModel;
  String? _selectedYear;
  String? _selectedVariant;
  String? _selectedBatteryPack;

  final List<String> _variants = [
    'Standard Range',
    'Long Range',
    'Performance',
    'Extended Range',
    'AWD',
    'RWD',
    'Plus',
    'Premium',
    'Base',
    'Sport',
  ];

  final List<String> _batteryPacks = [
    '40 kWh',
    '50 kWh',
    '60 kWh',
    '62 kWh',
    '64 kWh',
    '75 kWh',
    '77 kWh',
    '82 kWh',
    '100 kWh',
    '108 kWh',
  ];

  final List<String> _brands = [
    'Tesla',
    'Nissan',
    'Chevrolet',
    'BMW',
    'Audi',
    'Mercedes-Benz',
    'Hyundai',
    'Kia',
    'Ford',
    'Volkswagen',
    'Porsche',
    'Rivian',
    'Lucid',
    'Other',
  ];

  final Map<String, List<String>> _modelsByBrand = {
    'Tesla': ['Model 3', 'Model S', 'Model X', 'Model Y'],
    'Nissan': ['Leaf', 'Ariya'],
    'Chevrolet': ['Bolt EV', 'Bolt EUV'],
    'BMW': ['i3', 'i4', 'iX', 'iX3'],
    'Audi': ['e-tron', 'e-tron GT', 'Q4 e-tron'],
    'Mercedes-Benz': ['EQC', 'EQS', 'EQE', 'EQA'],
    'Hyundai': ['Ioniq 5', 'Kona Electric', 'Ioniq 6'],
    'Kia': ['EV6', 'Niro EV', 'Soul EV'],
    'Ford': ['Mustang Mach-E', 'F-150 Lightning'],
    'Volkswagen': ['ID.4', 'ID.3', 'e-Golf'],
    'Porsche': ['Taycan'],
    'Rivian': ['R1T', 'R1S'],
    'Lucid': ['Air'],
  };

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(
      10,
      (index) => (currentYear - index).toString(),
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(
              MediaQuery.of(context).size.width < 600 ? 16 : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logoes.png',
                        width: 80,
                        height: 80,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Add Your Vehicle',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Groote',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Help us provide you with the best charging experience',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vehicle Brand
                      const Text(
                        'Vehicle Brand',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.directions_car),
                          hintText: 'Select your vehicle brand',
                        ),
                        initialValue: _selectedBrand,
                        items: _brands.map((brand) {
                          return DropdownMenuItem(
                            value: brand,
                            child: Text(brand),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedBrand = value;
                            _selectedModel = null;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a vehicle brand';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Vehicle Model
                      const Text(
                        'Vehicle Model',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.electric_car),
                          hintText: 'Select your vehicle model',
                        ),
                        initialValue: _selectedModel,
                        items:
                            (_selectedBrand != null &&
                                _modelsByBrand.containsKey(_selectedBrand))
                            ? _modelsByBrand[_selectedBrand]!.map((model) {
                                return DropdownMenuItem(
                                  value: model,
                                  child: Text(model),
                                );
                              }).toList()
                            : [],
                        onChanged: _selectedBrand == null
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedModel = value;
                                });
                              },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a vehicle model';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Vehicle Year
                      const Text(
                        'Year',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.calendar_today),
                          hintText: 'Select year',
                        ),
                        initialValue: _selectedYear,
                        items: years.map((year) {
                          return DropdownMenuItem(
                            value: year,
                            child: Text(year),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedYear = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a year';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Variant
                      const Text(
                        'Variant',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.settings),
                          hintText: 'Select variant',
                        ),
                        initialValue: _selectedVariant,
                        items: _variants.map((variant) {
                          return DropdownMenuItem(
                            value: variant,
                            child: Text(variant),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedVariant = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select vehicle variant';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // License Plate
                      const Text(
                        'License Plate Number',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.credit_card),
                          hintText: 'KL XX AB XXXX',
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter license plate number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Battery Pack (Optional)
                      const Text(
                        'Battery Pack - Optional',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.battery_charging_full),
                          hintText: 'Select battery pack',
                        ),
                        initialValue: _selectedBatteryPack,
                        items: _batteryPacks.map((pack) {
                          return DropdownMenuItem(
                            value: pack,
                            child: Text(pack),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedBatteryPack = value;
                          });
                        },
                      ),
                      const SizedBox(height: 32),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const HomePage(initialIndex: 1),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Skip Button
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const HomePage(initialIndex: 1),
                              ),
                            );
                          },
                          child: Text(
                            'Skip for now',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Adding your vehicle details helps us recommend compatible charging stations, estimate charging times, and provide personalized charging suggestions.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
