// lib/widgets/loan_products/edit_product_modal.dart
import 'package:flutter/material.dart';

class EditProductModal extends StatefulWidget {
  final Map<String, dynamic> product;
  final VoidCallback onProductUpdated;

  const EditProductModal({
    super.key,
    required this.product,
    required this.onProductUpdated,
  });

  @override
  State<EditProductModal> createState() => _EditProductModalState();
}

class _EditProductModalState extends State<EditProductModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _interestRateController = TextEditingController();
  final TextEditingController _durationTermController = TextEditingController();
  final TextEditingController _minAmountController = TextEditingController();
  final TextEditingController _maxAmountController = TextEditingController();
  final TextEditingController _serviceFeeController = TextEditingController();
  final TextEditingController _serviceFeePercentageController = TextEditingController();
  final TextEditingController _penaltyRateController = TextEditingController();
  final TextEditingController _gracePeriodController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedSchedule = '';
  String _selectedDurationUnit = 'months';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Populate form with product data
    _nameController.text = widget.product['name'] ?? '';
    _interestRateController.text = widget.product['interest_rate']?.toString() ?? '';
    _durationTermController.text = widget.product['duration_term']?.toString() ?? '';
    _minAmountController.text = widget.product['min_amount']?.toString() ?? '';
    _maxAmountController.text = widget.product['max_amount']?.toString() ?? '';
    _serviceFeeController.text = widget.product['service_fee']?.toString() ?? '';
    _serviceFeePercentageController.text = widget.product['service_fee_percentage']?.toString() ?? '';
    _penaltyRateController.text = widget.product['penalty_rate']?.toString() ?? '';
    _gracePeriodController.text = widget.product['grace_period']?.toString() ?? '';
    _descriptionController.text = widget.product['description'] ?? '';
    _selectedSchedule = widget.product['repayment_schedule'] ?? '';
    _selectedDurationUnit = widget.product['duration_unit'] ?? 'months';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _interestRateController.dispose();
    _durationTermController.dispose();
    _minAmountController.dispose();
    _maxAmountController.dispose();
    _serviceFeeController.dispose();
    _serviceFeePercentageController.dispose();
    _penaltyRateController.dispose();
    _gracePeriodController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateProduct() {
    // Validate fields
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter product name', Colors.red);
      return;
    }
    if (_interestRateController.text.trim().isEmpty) {
      _showSnackBar('Please enter interest rate', Colors.red);
      return;
    }
    if (_durationTermController.text.trim().isEmpty) {
      _showSnackBar('Please enter duration term', Colors.red);
      return;
    }
    if (_selectedSchedule.isEmpty) {
      _showSnackBar('Please select repayment schedule', Colors.red);
      return;
    }
    if (_minAmountController.text.trim().isEmpty) {
      _showSnackBar('Please enter minimum amount', Colors.red);
      return;
    }
    if (_maxAmountController.text.trim().isEmpty) {
      _showSnackBar('Please enter maximum amount', Colors.red);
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
      widget.onProductUpdated();
      _showSnackBar('Product updated successfully', Colors.green);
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
        width: 700,
        constraints: const BoxConstraints(
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Loan Product',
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
                    // Product Name
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Product Name', true),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _nameController,
                          decoration: _buildInputDecoration('e.g., Business Loan, Emergency Loan'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Interest Rate and Schedule
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Interest Rate (%)', true),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _interestRateController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 12.5'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Repayment Schedule', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedSchedule.isNotEmpty ? _selectedSchedule : null,
                                isExpanded: true,
                                decoration: _buildDropdownDecoration(),
                                hint: const Text(
                                  'Select Schedule',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'equal_installment',
                                    child: Text('Equal Installment (Flat Rate)'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'balloon',
                                    child: Text('Balloon Payment'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'reducing_balance',
                                    child: Text('Reducing Balance (EMI)'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSchedule = value ?? '';
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Duration Term and Unit
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Duration Term', true),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _durationTermController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 12'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Duration Unit', true),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedDurationUnit,
                                isExpanded: true,
                                decoration: _buildDropdownDecoration(),
                                items: const [
                                  DropdownMenuItem(value: 'days', child: Text('Days')),
                                  DropdownMenuItem(value: 'weeks', child: Text('Weeks')),
                                  DropdownMenuItem(value: 'months', child: Text('Months')),
                                  DropdownMenuItem(value: 'years', child: Text('Years')),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedDurationUnit = value ?? 'months';
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Min and Max Amount
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Minimum Amount (TSh)', true),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _minAmountController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 100000'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Maximum Amount (TSh)', true),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _maxAmountController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 5000000'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Service Fee and Penalty
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Service Fee (Fixed)', false),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _serviceFeeController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 10000'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Service Fee (%)', false),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _serviceFeePercentageController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 2'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Penalty Rate and Grace Period
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Penalty Rate (%)', false),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _penaltyRateController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 5'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Grace Period (Days)', false),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _gracePeriodController,
                                keyboardType: TextInputType.number,
                                decoration: _buildInputDecoration('e.g., 7'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Description
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Description', false),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: _buildInputDecoration('Enter product description...'),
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
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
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
                  onPressed: _isLoading ? null : _updateProduct,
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
                      : const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.save, size: 18),
                              SizedBox(width: 8),
                              Text('Update Product'),
                            ],
                          ),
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