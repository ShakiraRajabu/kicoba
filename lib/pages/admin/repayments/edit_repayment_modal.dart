// lib/widgets/loan_repayments/edit_repayment_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditRepaymentModal extends StatefulWidget {
  final Map<String, dynamic> repayment;
  final List<Map<String, dynamic>> paymentMethods;
  final VoidCallback onRepaymentUpdated;

  const EditRepaymentModal({
    super.key,
    required this.repayment,
    required this.paymentMethods,
    required this.onRepaymentUpdated,
  });

  @override
  State<EditRepaymentModal> createState() => _EditRepaymentModalState();
}

class _EditRepaymentModalState extends State<EditRepaymentModal> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedPaymentMethodId;
  DateTime? _selectedPaymentDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.repayment['amount_paid'].toString();
    _notesController.text = widget.repayment['notes'] ?? '';
    _selectedPaymentMethodId = widget.repayment['payment_method']['id'].toString();
    _selectedPaymentDate = widget.repayment['payment_date'];
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateRepayment() {
    // Validate fields
    if (_amountController.text.trim().isEmpty) {
      _showSnackBar('Please enter payment amount', Colors.red);
      return;
    }
    if (_selectedPaymentMethodId == null) {
      _showSnackBar('Please select payment method', Colors.red);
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
      
      if (!mounted) return;
      Navigator.pop(context);
      widget.onRepaymentUpdated();
      _showSnackBar('Repayment updated successfully', Colors.green);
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
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 600,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Repayment',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            
            SingleChildScrollView(
              child: Column(
                children: [
                  // Repayment Details
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Repayment Details:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow('Payment ID:', '#${widget.repayment['id']}'),
                        _buildDetailRow('Member:', widget.repayment['member']['full_name']),
                        _buildDetailRow('Loan Product:', widget.repayment['product']['name']),
                        _buildDetailRow('Original Amount:', '${_formatCurrency(widget.repayment['amount_paid'])} TZS'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Payment Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Payment Amount', true),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: _buildInputDecoration('Enter payment amount'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Payment Method
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Payment Method', true),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedPaymentMethodId,
                        decoration: _buildDropdownDecoration(),
                        hint: const Text(
                          'Select Payment Method',
                          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                        ),
                        items: [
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
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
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
                ],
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
                    style: TextStyle(
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _updateRepayment,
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
                            Text('Update Payment'),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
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