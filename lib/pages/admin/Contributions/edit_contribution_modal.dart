// lib/widgets/contributions/edit_contribution_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditContributionModal extends StatefulWidget {
  final Map<String, dynamic> contribution;
  final List<Map<String, dynamic>> members;
  final List<Map<String, dynamic>> contributionTypes;
  final List<Map<String, dynamic>> paymentMethods;
  final List<Map<String, dynamic>> cycles;
  final VoidCallback onContributionUpdated;

  const EditContributionModal({
    super.key,
    required this.contribution,
    required this.members,
    required this.contributionTypes,
    required this.paymentMethods,
    required this.cycles,
    required this.onContributionUpdated,
  });

  @override
  State<EditContributionModal> createState() => _EditContributionModalState();
}

class _EditContributionModalState extends State<EditContributionModal> {
  // Form fields
  String? _selectedMemberId;
  String? _selectedTypeId;
  String? _selectedCycleId;
  String? _selectedPaymentMethodId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedPaymentDate;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Populate form with existing data
    _selectedMemberId = widget.contribution['member_id']?.toString() ?? 
        widget.contribution['member']['id']?.toString();
    _selectedTypeId = widget.contribution['type']['id']?.toString();
    _selectedCycleId = widget.contribution['cycle']['id']?.toString();
    _selectedPaymentMethodId = widget.contribution['payment_method']['id']?.toString();
    _amountController.text = widget.contribution['amount']?.toString() ?? '';
    _notesController.text = widget.contribution['notes'] ?? '';
    _selectedPaymentDate = widget.contribution['payment_date'];
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateContribution() {
    // Validate fields
    if (_selectedMemberId == null) {
      _showSnackBar('Please select a member', Colors.red);
      return;
    }
    if (_selectedTypeId == null) {
      _showSnackBar('Please select contribution type', Colors.red);
      return;
    }
    if (_amountController.text.trim().isEmpty) {
      _showSnackBar('Please enter amount', Colors.red);
      return;
    }
    if (_selectedPaymentDate == null) {
      _showSnackBar('Please select payment date', Colors.red);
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
      widget.onContributionUpdated();
      _showSnackBar('Contribution updated successfully', Colors.green);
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 600,
        constraints: const BoxConstraints(
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Contribution',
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
                    // Member
                    Column(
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
                    const SizedBox(height: 12),
                    
                    // Contribution Type
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Contribution Type', true),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _selectedTypeId,
                          decoration: _buildDropdownDecoration(),
                          hint: const Text(
                            'Select type',
                            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Select type'),
                            ),
                            ...widget.contributionTypes.map((type) {
                              return DropdownMenuItem<String>(
                                value: type['id'].toString(),
                                child: Text(type['name']),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedTypeId = value;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Cycle
                    Column(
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
                    const SizedBox(height: 12),
                    
                    // Amount
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Amount', true),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: _buildInputDecoration('Enter amount'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Payment Date
                    Column(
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
                    const SizedBox(height: 12),
                    
                    // Payment Method
                    Column(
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
                    const SizedBox(height: 12),
                    
                    // Notes
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Notes', false),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: _buildInputDecoration('Optional notes'),
                        ),
                      ],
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
                  onPressed: _isLoading ? null : _updateContribution,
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
                            Icon(Icons.save, size: 18),
                            SizedBox(width: 8),
                            Text('Update Contribution'),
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