// lib/widgets/loan_applications/create_loan_application_modal.dart
import 'package:flutter/material.dart';

class CreateLoanApplicationModal extends StatefulWidget {
  final List<Map<String, dynamic>> members;
  final List<Map<String, dynamic>> products;
  final VoidCallback onApplicationCreated;

  const CreateLoanApplicationModal({
    super.key,
    required this.members,
    required this.products,
    required this.onApplicationCreated,
  });

  @override
  State<CreateLoanApplicationModal> createState() => _CreateLoanApplicationModalState();
}

class _CreateLoanApplicationModalState extends State<CreateLoanApplicationModal> {
  String? _selectedMemberId;
  String? _selectedProductId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final List<Map<String, dynamic>> _guarantors = [];
  bool _isLoading = false;

  void _addGuarantor() {
    setState(() {
      _guarantors.add({
        'member_id': null,
        'amount': null,
      });
    });
  }

  void _removeGuarantor(int index) {
    setState(() {
      _guarantors.removeAt(index);
    });
  }

  void _submitApplication() {
    // Validate fields
    if (_selectedMemberId == null) {
      _showSnackBar('Please select a member', Colors.red);
      return;
    }
    if (_selectedProductId == null) {
      _showSnackBar('Please select a loan product', Colors.red);
      return;
    }
    if (_amountController.text.trim().isEmpty) {
      _showSnackBar('Please enter the amount', Colors.red);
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
      
      if (!mounted) return;
      Navigator.pop(context);
      widget.onApplicationCreated();
      _showSnackBar('Loan application submitted successfully', Colors.green);
      _clearForm();
    });
  }

  void _clearForm() {
    _selectedMemberId = null;
    _selectedProductId = null;
    _amountController.clear();
    _notesController.clear();
    _guarantors.clear();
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
        width: 700,
        constraints: const BoxConstraints(
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'New Loan Application',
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
                    // Member and Product Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Member', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedMemberId,
                                isExpanded: true,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select Member',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select Member'),
                                  ),
                                  ...widget.members.map((member) {
                                    return DropdownMenuItem<String>(
                                      value: member['id'].toString(),
                                      child: Text(member['full_name']),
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
                              _buildLabel('Loan Product', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedProductId,
                                isExpanded: true,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select Product',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select Product'),
                                  ),
                                  ...widget.products.map((product) {
                                    return DropdownMenuItem<String>(
                                      value: product['id'].toString(),
                                      child: Text('${product['name']} (${product['interest_rate']}%)'),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedProductId = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Amount Requested
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Amount Requested', true),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _amountController,
                          decoration: _buildInputDecoration('Enter amount requested'),
                          keyboardType: TextInputType.number,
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
                          maxLines: 2,
                          decoration: _buildInputDecoration('Enter notes (optional)'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Guarantors
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const Text(
                          'Guarantors (Optional)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _addGuarantor,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add Guarantor'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Guarantor List
                    ..._guarantors.asMap().entries.map((entry) {
                      final index = entry.key;
                      final guarantor = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                initialValue: guarantor['member_id'],
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select Guarantor',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text('Select Guarantor'),
                                  ),
                                  ...widget.members.map((member) {
                                    return DropdownMenuItem<String>(
                                      value: member['id'].toString(),
                                      child: Text(member['full_name']),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _guarantors[index]['member_id'] = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: TextField(
                                decoration: _buildInputDecoration('Amount'),
                                keyboardType: TextInputType.number,
                                onChanged: (value) {
                                  setState(() {
                                    _guarantors[index]['amount'] = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => _removeGuarantor(index),
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            
            // Actions
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _clearForm();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitApplication,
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
                      : const Text('Submit Application'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool required) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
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
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFF2563EB),
          width: 2,
        ),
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
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFF2563EB),
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }
}