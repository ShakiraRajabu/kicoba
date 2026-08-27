// lib/widgets/loan_repayments/record_payment_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecordPaymentModal extends StatefulWidget {
  final List<Map<String, dynamic>> activeLoans;
  final List<Map<String, dynamic>> paymentMethods;
  final List<Map<String, dynamic>> assetAccounts;
  final String? preSelectedLoanId;
  final String? preSelectedInstallmentId;
  final VoidCallback onPaymentRecorded;

  const RecordPaymentModal({
    super.key,
    required this.activeLoans,
    required this.paymentMethods,
    required this.assetAccounts,
    this.preSelectedLoanId,
    this.preSelectedInstallmentId,
    required this.onPaymentRecorded,
  });

  @override
  State<RecordPaymentModal> createState() => _RecordPaymentModalState();
}

class _RecordPaymentModalState extends State<RecordPaymentModal> {
  String? _selectedLoanId;
  String? _selectedInstallmentId;
  String? _selectedPaymentMethodId;
  String? _selectedDestinationAccountId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedPaymentDate;
  bool _isLoading = false;

  Map<String, dynamic>? _selectedLoan;
  Map<String, dynamic>? _selectedInstallment;

  @override
  void initState() {
    super.initState();
    _selectedPaymentDate = DateTime.now();
    
    // Pre-select loan and installment if provided
    if (widget.preSelectedLoanId != null) {
      _selectedLoanId = widget.preSelectedLoanId;
      _selectedLoan = widget.activeLoans.firstWhere(
        (loan) => loan['id'] == widget.preSelectedLoanId,
        orElse: () => {},
      );
      
      if (widget.preSelectedInstallmentId != null && _selectedLoan != null) {
        _selectedInstallmentId = widget.preSelectedInstallmentId;
        _selectedInstallment = _selectedLoan!['installments'].firstWhere(
          (inst) => inst['id'] == widget.preSelectedInstallmentId,
          orElse: () => {},
        );
        if (_selectedInstallment != null) {
          _amountController.text = _selectedInstallment!['outstanding'].toString();
        }
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    // Validate fields
    if (_selectedLoanId == null) {
      _showSnackBar('Please select a loan', Colors.red);
      return;
    }
    if (_amountController.text.trim().isEmpty) {
      _showSnackBar('Please enter payment amount', Colors.red);
      return;
    }
    if (_selectedPaymentMethodId == null) {
      _showSnackBar('Please select payment method', Colors.red);
      return;
    }
    if (_selectedDestinationAccountId == null) {
      _showSnackBar('Please select destination account', Colors.red);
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
      widget.onPaymentRecorded();
      _showSnackBar('Payment recorded successfully', Colors.green);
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
        width: 700,
        constraints: const BoxConstraints(
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Record Loan Payment',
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
                    // Select Loan
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Select Loan', true),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedLoanId,
                          decoration: _buildDropdownDecoration(),
                          hint: const Text(
                            'Select Active Loan',
                            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Select Active Loan'),
                            ),
                            ...widget.activeLoans.map((loan) {
                              return DropdownMenuItem<String>(
                                value: loan['id'].toString(),
                                child: Text(
                                  '#${loan['id']} - ${loan['member']['full_name']} (${loan['product']['name']}) - Outstanding: ${_formatCurrency(loan['outstanding_balance'])} TZS',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedLoanId = value;
                              _selectedLoan = widget.activeLoans.firstWhere(
                                (loan) => loan['id'] == value,
                                orElse: () => {},
                              );
                              _selectedInstallmentId = null;
                              _selectedInstallment = null;
                              _amountController.clear();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Loan Details
                    if (_selectedLoan != null) ...[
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
                              'Loan Details:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildDetailRow('Member:', _selectedLoan!['member']['full_name']),
                            _buildDetailRow('Product:', _selectedLoan!['product']['name']),
                            _buildDetailRow('Total Payable:', '${_formatCurrency(_selectedLoan!['total_payable'])} TZS'),
                            _buildDetailRow('Outstanding Balance:', '${_formatCurrency(_selectedLoan!['outstanding_balance'])} TZS'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    
                    // Select Installment
                    if (_selectedLoan != null) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Select Installment (Optional)', false),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedInstallmentId,
                            decoration: _buildDropdownDecoration(),
                            hint: const Text(
                              'General Payment',
                              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('General Payment'),
                              ),
                              ...(_selectedLoan!['installments'] ?? [])
                                  .where((inst) => inst['status'] != 'Paid')
                                  .map((installment) {
                                return DropdownMenuItem<String>(
                                  value: installment['id'].toString(),
                                  child: Text(
                                    'Installment #${installment['installment_number']} - Due: ${DateFormat('yyyy-MM-dd').format(installment['due_date'])} - Remaining: ${_formatCurrency(installment['outstanding'])} TZS',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedInstallmentId = value;
                                if (value != null && _selectedLoan != null) {
                                  _selectedInstallment = _selectedLoan!['installments'].firstWhere(
                                    (inst) => inst['id'] == value,
                                    orElse: () => {},
                                  );
                                  if (_selectedInstallment != null) {
                                    _amountController.text = _selectedInstallment!['outstanding'].toString();
                                  }
                                } else {
                                  _selectedInstallment = null;
                                  _amountController.clear();
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    
                    // Installment Details
                    if (_selectedInstallment != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedInstallment!['status'] == 'Partial'
                              ? Colors.orange.withValues(alpha: 0.1)
                              : _selectedInstallment!['is_overdue'] == true
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _selectedInstallment!['status'] == 'Partial'
                                ? Colors.orange
                                : _selectedInstallment!['is_overdue'] == true
                                    ? Colors.red
                                    : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Installment #${_selectedInstallment!['installment_number']} Payment',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _selectedInstallment!['status'] == 'Partial'
                                        ? Colors.orange.withValues(alpha: 0.1)
                                        : Colors.grey.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _selectedInstallment!['status'],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _selectedInstallment!['status'] == 'Partial'
                                          ? Colors.orange.shade700
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildDetailRow('Total Due:', '${_formatCurrency(_selectedInstallment!['total_due'])} TZS'),
                            _buildDetailRow('Already Paid:', '${_formatCurrency(_selectedInstallment!['amount_paid'])} TZS'),
                            _buildDetailRow('Remaining Balance:', '${_formatCurrency(_selectedInstallment!['outstanding'])} TZS', bold: true, color: Colors.red),
                            _buildDetailRow('Due Date:', DateFormat('yyyy-MM-dd').format(_selectedInstallment!['due_date'])),
                            if (_selectedInstallment!['is_overdue'] == true)
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  'OVERDUE',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            const Divider(height: 16),
                            Text(
                              _selectedInstallment!['status'] == 'Partial'
                                  ? 'Complete the payment for this installment. Amount pre-filled with remaining balance.'
                                  : 'Make a full or partial payment for this installment.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    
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
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Select Payment Method'),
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
                    
                    // Destination Account
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Deposit To Account', true),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDestinationAccountId,
                          decoration: _buildDropdownDecoration(),
                          hint: const Text(
                            'Select Account',
                            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Select Account'),
                            ),
                            ...widget.assetAccounts.map((account) {
                              return DropdownMenuItem<String>(
                                value: account['id'].toString(),
                                child: Text('${account['account_code']} - ${account['account_name']}'),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedDestinationAccountId = value;
                            });
                          },
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Which account will receive this payment?',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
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
                  onPressed: _isLoading ? null : _submitPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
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
                      : const Text('Record Payment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool bold = false, Color? color}) {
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
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color ?? const Color(0xFF0F172A),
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