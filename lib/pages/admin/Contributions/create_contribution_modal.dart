// lib/widgets/contributions/create_contribution_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CreateContributionModal extends StatefulWidget {
  final List<Map<String, dynamic>> members;
  final List<Map<String, dynamic>> contributionTypes;
  final List<Map<String, dynamic>> paymentMethods;
  final List<Map<String, dynamic>> cycles;
  final VoidCallback onContributionCreated;

  const CreateContributionModal({
    super.key,
    required this.members,
    required this.contributionTypes,
    required this.paymentMethods,
    required this.cycles,
    required this.onContributionCreated,
  });

  @override
  State<CreateContributionModal> createState() => _CreateContributionModalState();
}

class _CreateContributionModalState extends State<CreateContributionModal> {
  // Form fields
  String? _selectedMemberId;
  DateTime? _selectedPaymentDate;
  String? _selectedPaymentMethodId;
  String? _selectedCycleId;
  final TextEditingController _notesController = TextEditingController();
  
  // Contribution rows
  List<Map<String, dynamic>> _contributionRows = [];
  
  // Loading state
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedPaymentDate = DateTime.now();
    // Add initial empty row
    _addContributionRow();
  }

  @override
  void dispose() {
    _notesController.dispose();
    for (final row in _contributionRows) {
      (row['unitsCtrl'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  void _addContributionRow() {
    setState(() {
      _contributionRows.add({
        'type_id': null,
        'units': 1,
        'amount_per_unit': 0.0,
        'unitsCtrl': TextEditingController(text: '1'),
      });
    });
  }

  void _removeContributionRow(int index) {
    if (_contributionRows.length > 1) {
      setState(() {
        _contributionRows.removeAt(index);
      });
    }
  }

  void _selectContributionType(String typeId, int index) {
    final selectedType = widget.contributionTypes.firstWhere(
      (type) => type['id'] == typeId,
      orElse: () => {},
    );
    
    setState(() {
      _contributionRows[index]['type_id'] = typeId;
      _contributionRows[index]['amount_per_unit'] = selectedType['amount_per_unit'] ?? 0.0;
    });
  }

  void _updateContributionUnits(String value, int index) {
    final units = int.tryParse(value) ?? 0;
    setState(() {
      _contributionRows[index]['units'] = units > 0 ? units : 1;
    });
  }

  double _calculateSubtotal(Map<String, dynamic> row) {
    final units = (row['units'] ?? 1) as int;
    final amountPerUnit = (row['amount_per_unit'] ?? 0.0) as double;
    return units * amountPerUnit;
  }

  double _calculateGrandTotal() {
    double total = 0.0;
    for (var row in _contributionRows) {
      total += _calculateSubtotal(row);
    }
    return total;
  }

  void _submitContribution() {
    // Validate fields
    if (_selectedMemberId == null) {
      _showSnackBar('Please select a member', Colors.red);
      return;
    }
    if (_selectedPaymentDate == null) {
      _showSnackBar('Please select payment date', Colors.red);
      return;
    }
    if (_selectedCycleId == null) {
      _showSnackBar('Please select a cycle', Colors.red);
      return;
    }
    
    // Validate rows
    bool hasValidRow = false;
    for (var row in _contributionRows) {
      if (row['type_id'] != null && (row['units'] ?? 0) > 0) {
        hasValidRow = true;
        break;
      }
    }
    
    if (!hasValidRow) {
      _showSnackBar('Please add at least one valid contribution section', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
      });
      
      Navigator.pop(context);
      widget.onContributionCreated();
      _showSnackBar('Contributions saved successfully', Colors.green);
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

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal = _calculateGrandTotal();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 800,
        constraints: const BoxConstraints(
          maxHeight: 700,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Contributions (Multiple Sections)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Form Row 1: Member and Payment Date
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Member', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedMemberId,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select member',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select member'),
                                  ),
                                  ...widget.members.map((member) {
                                    return DropdownMenuItem<String>(
                                      value: member['id'].toString(),
                                      child: Text(
                                        '${member['name']} (${member['member_number']})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedMemberId = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Payment Date', true),
                              const SizedBox(height: 4),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _selectedPaymentDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: const ColorScheme.light(
                                            primary: Color(0xFF2563EB),
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _selectedPaymentDate = picked;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                    borderRadius: BorderRadius.circular(8),
                                    color: const Color(0xFFF8FAFC),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _selectedPaymentDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_selectedPaymentDate!)
                                            : 'Select date',
                                        style: TextStyle(
                                          color: _selectedPaymentDate != null
                                              ? const Color(0xFF0F172A)
                                              : const Color(0xFF94A3B8),
                                          fontSize: 13,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 18,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Form Row 2: Payment Method and Cycle
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Payment Method', false),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedPaymentMethodId,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select method',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select method'),
                                  ),
                                  ...widget.paymentMethods.map((method) {
                                    return DropdownMenuItem<String>(
                                      value: method['id'].toString(),
                                      child: Text(method['method_name']),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPaymentMethodId = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Vicoba Cycle', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedCycleId,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select cycle',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select cycle'),
                                  ),
                                  ...widget.cycles.map((cycle) {
                                    return DropdownMenuItem<String>(
                                      value: cycle['id'].toString(),
                                      child: Text(cycle['name']),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCycleId = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Notes
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Notes (applies to all)', false),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: _buildInputDecoration('Optional notes'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 16),
                    
                    // Contribution Sections
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Contribution Sections',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _addContributionRow,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Section'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Contribution Rows
                    ..._contributionRows.asMap().entries.map((entry) {
                      final index = entry.key;
                      final row = entry.value;
                      final subtotal = _calculateSubtotal(row);
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            // Contribution Type
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Contribution Type', true),
                                  const SizedBox(height: 4),
                                  DropdownButtonFormField<String>(
                                    value: row['type_id'],
                                    decoration: _buildDropdownDecoration(),
                                    hint: const Text(
                                      'Select type',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text('Select type'),
                                      ),
                                      ...widget.contributionTypes.map((type) {
                                        return DropdownMenuItem<String>(
                                          value: type['id'].toString(),
                                          child: Text(
                                            '${type['name']} (${_formatCurrency(type['amount_per_unit'])} TSh/unit)',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        _selectContributionType(value, index);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            
                            // Units
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Units', true),
                                  const SizedBox(height: 4),
                                  TextField(
                                    controller:
                                        row['unitsCtrl'] as TextEditingController,
                                    keyboardType: TextInputType.number,
                                    decoration: _buildInputDecoration('0'),
                                    onChanged: (value) {
                                      _updateContributionUnits(value, index);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            
                            // Amount/Unit (Readonly)
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Amount/Unit', false),
                                  const SizedBox(height: 4),
                                  TextField(
                                    enabled: false,
                                    controller: TextEditingController(
                                      text: _formatCurrency(row['amount_per_unit'] ?? 0.0),
                                    ),
                                    decoration: _buildInputDecoration('0.00'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const Text(
                                    'Auto-filled',
                                    style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            
                            // Subtotal (Readonly)
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Subtotal', false),
                                  const SizedBox(height: 4),
                                  TextField(
                                    enabled: false,
                                    controller: TextEditingController(
                                      text: _formatCurrency(subtotal),
                                    ),
                                    decoration: _buildInputDecoration('0.00'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            
                            // Remove Button
                            Expanded(
                              flex: 1,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: _contributionRows.length > 1 
                                        ? () => _removeContributionRow(index)
                                        : null,
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'Remove section',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    
                    // Empty state
                    if (_contributionRows.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.orange),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No contribution sections added. Click "Add Section" to get started.',
                                style: TextStyle(color: Colors.orange),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Grand Total
                    if (_contributionRows.isNotEmpty && grandTotal > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF2563EB)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.credit_card, color: Color(0xFF2563EB)),
                                const SizedBox(width: 8),
                                const Text(
                                  'Grand Total:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'TSh ${_formatCurrency(grandTotal)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitContribution,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, size: 18),
                            SizedBox(width: 8),
                            Text('Save All Contributions'),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool required) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0F172A),
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF94A3B8),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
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

  InputDecoration _buildDropdownDecoration() {
    return InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }
}