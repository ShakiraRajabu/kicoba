// lib/pages/admin/Contributions/edit_contribution_type_modal.dart
import 'package:flutter/material.dart';

class EditContributionTypeModal extends StatefulWidget {
  final Map<String, dynamic> type;
  final VoidCallback onTypeUpdated;

  const EditContributionTypeModal({
    super.key,
    required this.type,
    required this.onTypeUpdated,
  });

  @override
  State<EditContributionTypeModal> createState() =>
      _EditContributionTypeModalState();
}

class _EditContributionTypeModalState
    extends State<EditContributionTypeModal> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountPerUnitController;
  late final TextEditingController _minAmountController;
  late final TextEditingController _descriptionController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.type['name'] ?? '');
    _amountPerUnitController = TextEditingController(
        text: widget.type['amount_per_unit']?.toString() ?? '');
    _minAmountController = TextEditingController(
        text: widget.type['min_amount']?.toString() ?? '');
    _descriptionController =
        TextEditingController(text: widget.type['description'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountPerUnitController.dispose();
    _minAmountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter type name', Colors.red);
      return;
    }
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context);
      widget.onTypeUpdated();
      _showSnackBar('Contribution type updated successfully', Colors.green);
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  InputDecoration _decoration(String hint, {String? label}) {
    return InputDecoration(
      labelText: label,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 450,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Contribution Type',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: _decoration('', label: 'Type Name *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountPerUnitController,
                keyboardType: TextInputType.number,
                decoration:
                    _decoration('', label: 'Amount Per Unit (Tsh) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _minAmountController,
                keyboardType: TextInputType.number,
                decoration: _decoration('', label: 'Minimum Amount (Tsh)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: _decoration('', label: 'Description'),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.save, size: 18),
                                SizedBox(width: 8),
                                Text('Update Type'),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
