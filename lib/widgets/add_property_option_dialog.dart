import 'package:material_ui/material_ui.dart';

import '../models/property_comparison.dart';

class AddPropertyOptionDialog extends StatefulWidget {
  const AddPropertyOptionDialog({super.key});

  @override
  State<AddPropertyOptionDialog> createState() =>
      _AddPropertyOptionDialogState();
}

class _AddPropertyOptionDialogState extends State<AddPropertyOptionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _localityController = TextEditingController();
  final _transitController = TextEditingController();
  final _configController = TextEditingController();
  final _rentController = TextEditingController();
  final _depositController = TextEditingController();
  final _maintenanceController = TextEditingController();
  final _utilitiesController = TextEditingController();
  final _facilitiesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _localityController.dispose();
    _transitController.dispose();
    _configController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _maintenanceController.dispose();
    _utilitiesController.dispose();
    _facilitiesController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  String? _validateAmount(String? value, String message) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) return message;
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final facilities = _facilitiesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final option = RentalPropertyOption(
      id: 'prop_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      locality: _localityController.text.trim(),
      distanceToTransit: _transitController.text.trim().isEmpty
          ? 'Nearby transit'
          : _transitController.text.trim(),
      configuration: _configController.text.trim().isEmpty
          ? '2 BHK'
          : _configController.text.trim(),
      monthlyRent: double.parse(_rentController.text.trim()),
      securityDeposit: double.parse(_depositController.text.trim()),
      maintenanceFee: double.tryParse(_maintenanceController.text.trim()) ?? 0,
      estimatedUtilities:
          double.tryParse(_utilitiesController.text.trim()) ?? 0,
      facilities: facilities.isEmpty ? ['Basic Amenities'] : facilities,
      isSelected: true,
    );
    Navigator.of(context).pop(option);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Property to Compare'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('comp_name_field'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Property name',
                  hintText: 'e.g. Maple Heights 3A',
                ),
                validator: (v) =>
                    _validateRequired(v, 'Enter a property name.'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_locality_field'),
                controller: _localityController,
                decoration: const InputDecoration(
                  labelText: 'Location / locality',
                  hintText: 'e.g. Whitefield Main Road',
                ),
                validator: (v) =>
                    _validateRequired(v, 'Enter the locality.'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_transit_field'),
                controller: _transitController,
                decoration: const InputDecoration(
                  labelText: 'Transit / commute (optional)',
                  hintText: 'e.g. 500 m to Metro',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_config_field'),
                controller: _configController,
                decoration: const InputDecoration(
                  labelText: 'Configuration (optional)',
                  hintText: 'e.g. 2 BHK • Semi-Furnished',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_rent_field'),
                controller: _rentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly rent (₹)',
                ),
                validator: (v) =>
                    _validateAmount(v, 'Enter a valid monthly rent.'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_deposit_field'),
                controller: _depositController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Security deposit (₹)',
                ),
                validator: (v) =>
                    _validateAmount(v, 'Enter a valid deposit amount.'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_maintenance_field'),
                controller: _maintenanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly maintenance (₹)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_utilities_field'),
                controller: _utilitiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Est. monthly utilities (₹)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('comp_facilities_field'),
                controller: _facilitiesController,
                decoration: const InputDecoration(
                  labelText: 'Facilities (comma-separated)',
                  hintText: 'Parking, Lift, Power Backup',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_property_option_button'),
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
