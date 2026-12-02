import 'package:flutter/material.dart';
import '../controllers/farm_controller.dart';
import '../models/farm_record.dart';
import '../widgets/custom_form_field.dart';

class AddRecordScreen extends StatefulWidget {
  final FarmController controller;
  const AddRecordScreen({super.key, required this.controller});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _metricController = TextEditingController();
  final _revenueController = TextEditingController(text: '0');
  final _expenseController = TextEditingController(text: '0');
  final _notesController = TextEditingController();

  String _category = 'Dairy';
  bool _isSaving = false;

  String _unitForCategory(String cat) {
    if (cat == 'Dairy') return 'Liters';
    if (cat == 'Goats & Sheep') return 'Head / Kg';
    return 'Trays';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _metricController.dispose();
    _revenueController.dispose();
    _expenseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final record = FarmRecord(
      category: _category,
      title: _titleController.text.trim(),
      metricValue: double.tryParse(_metricController.text.trim()) ?? 0.0,
      unit: _unitForCategory(_category),
      revenueKes: double.tryParse(_revenueController.text.trim()) ?? 0.0,
      expenseKes: double.tryParse(_expenseController.text.trim()) ?? 0.0,
      notes: _notesController.text.trim(),
      synced: false,
    );

    await widget.controller.addRecord(record);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Record saved offline to SQLite!'),
        backgroundColor: Color(0xFF059669),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Farm Record'),
        backgroundColor: const Color(0xFF0B1320),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Livestock / Poultry Enterprise',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['Dairy', 'Goats & Sheep', 'Poultry']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _category = val!),
              ),
              const SizedBox(height: 14),
              CustomFormField(
                label: 'Animal Tag / Batch Name',
                controller: _titleController,
                hint: 'e.g. Friesian Cow #04 or Layers House A',
              ),
              const SizedBox(height: 14),
              CustomFormField(
                label: 'Output Quantity (${_unitForCategory(_category)})',
                controller: _metricController,
                hint: 'e.g. 22.5',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      label: 'Sales Revenue (KES)',
                      controller: _revenueController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      label: 'Feed / Vet Cost (KES)',
                      controller: _expenseController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CustomFormField(
                label: 'Health / Feeding Notes',
                controller: _notesController,
                hint: 'Optional notes',
                requiredField: false,
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveRecord,
                icon: const Icon(Icons.save),
                label: Text(_isSaving ? 'Saving...' : 'Save Offline Record'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
