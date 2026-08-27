// lib/pages/admin/repayments/loan_repayments_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_payment_modal.dart';
import 'edit_repayment_modal.dart';
import 'delete_repayment_modal.dart';

class LoanRepaymentsPage extends StatefulWidget {
  const LoanRepaymentsPage({super.key});

  @override
  State<LoanRepaymentsPage> createState() => _LoanRepaymentsPageState();
}

class _LoanRepaymentsPageState extends State<LoanRepaymentsPage> {
  // Search controller
  final TextEditingController _searchController = TextEditingController();
  
  // Mock data
  List<Map<String, dynamic>> _repayments = [];
  List<Map<String, dynamic>> _filteredRepayments = [];
  List<Map<String, dynamic>> _activeLoans = [];
  List<Map<String, dynamic>> _paymentMethods = [];
  List<Map<String, dynamic>> _assetAccounts = [];
  
  // UI state
  bool _showOutstandingInstallments = true;
  
  // Selected items for modals
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterRepayments);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterRepayments);
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Mock payment methods
    _paymentMethods = [
      {'id': '1', 'method_name': 'Cash'},
      {'id': '2', 'method_name': 'Bank Transfer'},
      {'id': '3', 'method_name': 'Mobile Money'},
      {'id': '4', 'method_name': 'Cheque'},
    ];

    // Mock asset accounts
    _assetAccounts = [
      {'id': '1', 'account_code': 'CA-001', 'account_name': 'Cash Account'},
      {'id': '2', 'account_code': 'BK-001', 'account_name': 'Bank Account - CRDB'},
      {'id': '3', 'account_code': 'BK-002', 'account_name': 'Bank Account - NMB'},
    ];

    // Mock active loans with installments
    _activeLoans = [
      {
        'id': '1',
        'member': {'full_name': 'John Doe'},
        'product': {'name': 'Emergency Loan'},
        'outstanding_balance': 350000.0,
        'total_payable': 600000.0,
        'installments': [
          {
            'id': '1',
            'installment_number': 1,
            'due_date': DateTime.now().add(const Duration(days: -5)),
            'total_due': 100000.0,
            'amount_paid': 50000.0,
            'outstanding': 50000.0,
            'status': 'Partial',
            'is_overdue': true,
          },
          {
            'id': '2',
            'installment_number': 2,
            'due_date': DateTime.now().add(const Duration(days: 10)),
            'total_due': 100000.0,
            'amount_paid': 0.0,
            'outstanding': 100000.0,
            'status': 'Unpaid',
            'is_overdue': false,
          },
        ],
      },
      {
        'id': '2',
        'member': {'full_name': 'Jane Smith'},
        'product': {'name': 'Business Loan'},
        'outstanding_balance': 500000.0,
        'total_payable': 1200000.0,
        'installments': [
          {
            'id': '3',
            'installment_number': 1,
            'due_date': DateTime.now().add(const Duration(days: 3)),
            'total_due': 200000.0,
            'amount_paid': 0.0,
            'outstanding': 200000.0,
            'status': 'Unpaid',
            'is_overdue': false,
          },
        ],
      },
    ];

    // Mock repayments
    _repayments = List.generate(20, (index) {
      final loan = _activeLoans[index % _activeLoans.length];
      final method = _paymentMethods[index % _paymentMethods.length];
      final amount = 50000.0 + (index * 15000);
      final date = DateTime.now().subtract(Duration(days: index * 2));
      
      return {
        'id': index + 1,
        'loan': loan,
        'member': loan['member'],
        'product': loan['product'],
        'amount_paid': amount,
        'principal_paid': amount * 0.7,
        'interest_paid': amount * 0.3,
        'payment_method': method,
        'payment_date': date,
        'installment': index % 2 == 0 
            ? {'installment_number': (index % 3) + 1}
            : null,
      };
    });

    _filterRepayments();
  }

  void _filterRepayments() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      _filteredRepayments = List.from(_repayments);
    } else {
      _filteredRepayments = _repayments.where((repayment) {
        final memberName = repayment['member']['full_name'].toLowerCase();
        final repaymentId = repayment['id'].toString();
        return memberName.contains(query) || repaymentId.contains(query);
      }).toList();
    }
    
    _totalPages = (_filteredRepayments.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedRepayments() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredRepayments.sublist(
      start,
      end > _filteredRepayments.length ? _filteredRepayments.length : end,
    );
  }

  List<Map<String, dynamic>> _getUnpaidInstallments() {
    final unpaid = <Map<String, dynamic>>[];
    for (var loan in _activeLoans) {
      for (var installment in loan['installments']) {
        if (installment['status'] != 'Paid') {
          unpaid.add({
            'loan': loan,
            'installment': installment,
          });
        }
      }
    }
    return unpaid;
  }

  void _showRecordPaymentModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RecordPaymentModal(
        activeLoans: _activeLoans,
        paymentMethods: _paymentMethods,
        assetAccounts: _assetAccounts,
        onPaymentRecorded: () {
          _loadMockData();
        },
      ),
    );
  }

  void _showEditRepaymentModal(Map<String, dynamic> repayment) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditRepaymentModal(
        repayment: repayment,
        paymentMethods: _paymentMethods,
        onRepaymentUpdated: () {
          _loadMockData();
        },
      ),
    );
  }

  void _showDeleteRepaymentModal(Map<String, dynamic> repayment) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteRepaymentModal(
        repayment: repayment,
        onRepaymentDeleted: () {
          _loadMockData();
        },
      ),
    );
  }

  void _payInstallment(Map<String, dynamic> loan, Map<String, dynamic> installment) {
    // Show payment modal pre-filled with installment details
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RecordPaymentModal(
        activeLoans: _activeLoans,
        paymentMethods: _paymentMethods,
        assetAccounts: _assetAccounts,
        preSelectedLoanId: loan['id'],
        preSelectedInstallmentId: installment['id'],
        onPaymentRecorded: () {
          _loadMockData();
        },
      ),
    );
  }


  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedRepayments = _getPaginatedRepayments();
    final unpaidInstallments = _getUnpaidInstallments();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 16),
          
          // Search
          _buildSearch(),
          const SizedBox(height: 16),
          
          // Unpaid Installments
          if (unpaidInstallments.isNotEmpty)
            _buildUnpaidInstallments(unpaidInstallments),
          
          // Repayments Table
          _buildRepaymentsTable(paginatedRepayments),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Loan Repayments',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Home',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      const Text(
                        ' / Loan Repayments',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _showRecordPaymentModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Record Payment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by member name or repayment ID...',
          hintStyle: const TextStyle(fontSize: 13),
          prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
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
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          isDense: true,
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
        ),
      ),
    );
  }

  Widget _buildUnpaidInstallments(List<Map<String, dynamic>> installments) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.shade300,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    const Flexible(
                      child: Text(
                        'Outstanding Installments Requiring Payment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _showOutstandingInstallments = !_showOutstandingInstallments;
                    });
                  },
                  icon: Icon(
                    _showOutstandingInstallments 
                        ? Icons.visibility_off 
                        : Icons.visibility,
                    size: 16,
                  ),
                  label: Text(
                    _showOutstandingInstallments ? 'Hide' : 'Show',
                  ),
                ),
              ],
            ),
          ),
          
          // Body
          if (_showOutstandingInstallments)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 950,
                child: Column(
                  children: [
                    // Header Row
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: const [
                          Expanded(flex: 1, child: Text('Loan ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Product', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Installment #', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Due Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Total Due', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Paid', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Balance', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Action', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Body
                    ...installments.map((item) {
                      final loan = item['loan'];
                      final installment = item['installment'];
                      final isOverdue = installment['is_overdue'] ?? false;
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.shade50 : null,
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFFE2E8F0).withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                '#${loan['id']}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                loan['member']['full_name'],
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                loan['product']['name'],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '#${installment['installment_number']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2563EB),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _formatDate(installment['due_date']),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isOverdue ? Colors.red : const Color(0xFF64748B),
                                    ),
                                  ),
                                  if (isOverdue)
                                    const Text(
                                      'OVERDUE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.red,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                '${_formatCurrency(installment['total_due'])} TZS',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                '${_formatCurrency(installment['amount_paid'])} TZS',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                '${_formatCurrency(installment['outstanding'])} TZS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.red.shade700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: _buildInstallmentStatusBadge(installment['status']),
                            ),
                            Expanded(
                              flex: 1,
                              child: ElevatedButton.icon(
                                onPressed: () => _payInstallment(loan, installment),
                                icon: const Icon(Icons.payment, size: 14),
                                label: const Text('Pay Now'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  textStyle: const TextStyle(fontSize: 11),
                                  minimumSize: const Size(0, 30),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInstallmentStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    
    switch (status) {
      case 'Partial':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange.shade700;
        break;
      case 'Paid':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green.shade700;
        break;
      case 'Overdue':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red.shade700;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey.shade700;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRepaymentsTable(List<Map<String, dynamic>> repayments) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'All Repayments',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Table
          if (repayments.isEmpty)
            _buildEmptyState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 1050,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: const [
                          Expanded(flex: 1, child: Text('Payment ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Loan Product', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Amount Paid', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Principal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Interest', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Payment Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Installment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...repayments.map((repayment) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFFE2E8F0).withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              '#${repayment['id']}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              repayment['member']['full_name'],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              repayment['product']['name'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${_formatCurrency(repayment['amount_paid'])} TZS',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${_formatCurrency(repayment['principal_paid'])} TZS',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${_formatCurrency(repayment['interest_paid'])} TZS',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                repayment['payment_method']['method_name'],
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2563EB),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              _formatDate(repayment['payment_date']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: repayment['installment'] != null
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Installment #${repayment['installment']['installment_number']}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2563EB),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'General',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              children: [
                                IconButton(
                                  onPressed: () => _showEditRepaymentModal(repayment),
                                  icon: const Icon(Icons.edit, size: 18, color: Color(0xFF2563EB)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Edit',
                                ),
                                IconButton(
                                  onPressed: () => _showDeleteRepaymentModal(repayment),
                                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Delete',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          
          // Pagination
          if (_filteredRepayments.length > _itemsPerPage)
            _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No repayments found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start recording loan repayments.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredRepayments.length;
    final start = (_currentPage - 1) * _itemsPerPage + 1;
    final end = start + _itemsPerPage - 1 > totalItems ? totalItems : start + _itemsPerPage - 1;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(
            'Showing $start to $end of $totalItems entries',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: _currentPage > 1 ? () {
                  setState(() {
                    _currentPage--;
                  });
                } : null,
                icon: const Icon(Icons.chevron_left),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              ...List.generate(
                _totalPages > 5 ? 5 : _totalPages,
                (index) {
                  int pageNum;
                  if (_totalPages > 5) {
                    if (_currentPage <= 3) {
                      pageNum = index + 1;
                    } else if (_currentPage >= _totalPages - 2) {
                      pageNum = _totalPages - 4 + index;
                    } else {
                      pageNum = _currentPage - 2 + index;
                    }
                  } else {
                    pageNum = index + 1;
                  }
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _currentPage = pageNum;
                        });
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _currentPage == pageNum
                              ? const Color(0xFF2563EB)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _currentPage == pageNum
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            pageNum.toString(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _currentPage == pageNum
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                onPressed: _currentPage < _totalPages ? () {
                  setState(() {
                    _currentPage++;
                  });
                } : null,
                icon: const Icon(Icons.chevron_right),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
