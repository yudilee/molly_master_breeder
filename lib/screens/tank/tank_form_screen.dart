import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tank_provider.dart';
import '../../models/tank.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';

class TankFormScreen extends StatefulWidget {
  final Tank? tank;

  const TankFormScreen({super.key, this.tank});

  @override
  State<TankFormScreen> createState() => _TankFormScreenState();
}

class _TankFormScreenState extends State<TankFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _capacityController;
  late TextEditingController _notesController;
  String _selectedType = 'General';
  String? _imagePath;

  final List<String> _types = [
    'General',
    'Breeding',
    'Nursery',
    'Quarantine',
    'Display',
    'Grow-out',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tank?.name);
    _locationController = TextEditingController(text: widget.tank?.location);
    _capacityController = TextEditingController(
        text: widget.tank?.capacity != null ? widget.tank!.capacity.toString() : '');
    _notesController = TextEditingController(text: widget.tank?.notes);
    if (widget.tank != null) {
      _selectedType = widget.tank!.type;
      _imagePath = widget.tank!.imagePath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final tank = Tank(
        id: widget.tank?.id,
        name: _nameController.text,
        type: _selectedType,
        location: _locationController.text.isNotEmpty ? _locationController.text : null,
        capacity: double.tryParse(_capacityController.text),
        notes: _notesController.text,
        imagePath: _imagePath,
        createdAt: widget.tank?.createdAt ?? DateTime.now(),
      );

      if (widget.tank == null) {
        context.read<TankProvider>().addTank(tank);
      } else {
        context.read<TankProvider>().updateTank(tank);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tank == null ? 'Add New Tank' : 'Edit Tank'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ImagePickerWidget(
              imagePath: _imagePath,
              placeholder: 'Add Tank Photo',
              onImageSelected: (path) => setState(() => _imagePath = path),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: AppTheme.inputDecoration('Tank Name (e.g., Tank A1)'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: AppTheme.inputDecoration('Tank Type'),
              dropdownColor: AppTheme.surfaceDark,
              items: _types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: AppTheme.inputDecoration('Location (e.g., Room 1, Rack 2)'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _capacityController,
              decoration: AppTheme.inputDecoration('Capacity (Liters)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: AppTheme.inputDecoration('Notes'),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(widget.tank == null ? 'Create Tank' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
