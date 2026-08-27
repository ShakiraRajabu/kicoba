// lib/pages/admin/Loans/loan_applications/loan_applications_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../loan_products/loan_details_modal.dart';
import 'create_loan_application_modal.dart';

class LoanApplicationsPage extends StatefulWidget {
  const LoanApplicationsPage({super.key});

  @override
  State<LoanApplicationsPage> createState() => _LoanApplicationsPageState();
}

class _LoanApplicationsPageState extends State<LoanApplicationsPage> {
  // Search and filters
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = '';
  
  // Mock data
  List<Map<String, dynamic>> _loans = [];
  List<Map<String, dynamic>> _filteredLoans = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _assetAccounts = [];
  
  // Modal state
  bool _showApprovalDialog = false;
  Map<String, dynamic>? _selectedLoan;
  
  // Form state
  String? _sourceAccountId;
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterLoans);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterLoans);
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Mock members
    _members = List.generate(15, (index) {
      final names = [
        'John Doe', 'Jane Smith', 'Michael Brown', 'Sarah Wilson',
        'David Kim', 'Emily Davis', 'Robert Taylor', 'Lisa Anderson',
        'James Martin', 'Mary Johnson', 'William Moore', 'Patricia Lee',
        'Charles Clark', 'Barbara Wright', 'Thomas King'
      ];
      return {
        'id': index + 1,
        'full_name': names[index % names.length],
        'email': '${names[index % names.length].toLowerCase().replaceAll(' ', '.')}@example.com',
      };
    });

    // Mock products
    _products = [
      {'id': '1', 'name': 'Emergency Loan', 'interest_rate': 10.0},
      {'id': '2', 'name': 'Business Loan', 'interest_rate': 12.5},
      {'id': '3', 'name': 'Education Loan', 'interest_rate': 8.0},
      {'id': '4', 'name': 'Agricultural Loan', 'interest_rate': 9.5},
    ];

    // Mock asset accounts
    _assetAccounts = [
      {'id': '1', 'account_code': 'CA-001', 'account_name': 'Cash Account'},
      {'id': '2', 'account_code': 'BK-001', 'account_name': 'Bank Account - CRDB'},
      {'id': '3', 'account_code': 'BK-002', 'account_name': 'Bank Account - NMB'},
    ];

    // Mock loans
    final statuses = ['Pending', 'Approved', 'Disbursed', 'Completed', 'Rejected', 'Defaulted'];
    _loans = List.generate(25, (index) {
      final member = _members[index % _members.length];
      final product = _products[index % _products.length];
      final status = statuses[index % statuses.length];
      final amount = 500000 + (index * 250000);
      final totalPayable = amount * 1.12;
      final outstanding = status == 'Completed' || status == 'Rejected' 
          ? 0.0 
          : totalPayable * 0.6;
      
      return {
        'id': index + 1,
        'member': member,
        'product': product,
        'amount_requested': amount.toDouble(),
        'total_payable': totalPayable,
        'outstanding_balance': outstanding,
        'status': status,
        'created_at': DateTime.now().subtract(Duration(days: index * 3)),
      };
    });

    _filterLoans();
  }

  void _filterLoans() {
    final query = _searchController.text.toLowerCase().trim();
    
    _filteredLoans = _loans.where((loan) {
      // Search filter
      bool matchesSearch = true;
      if (query.isNotEmpty) {
        final memberName = loan['member']['full_name'].toLowerCase();
        final loanId = loan['id'].toString();
        matchesSearch = memberName.contains(query) || loanId.contains(query);
      }
      
      // Status filter
      bool matchesStatus = true;
      if (_selectedStatus.isNotEmpty) {
        matchesStatus = loan['status'] == _selectedStatus;
      }
      
      return matchesSearch && matchesStatus;
    }).toList();
    
    _totalPages = (_filteredLoans.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedLoans() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredLoans.sublist(
      start,
      end > _filteredLoans.length ? _filteredLoans.length : end,
    );
  }

  void _showCreateLoanModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => CreateLoanApplicationModal(
        members: _members,
        products: _products,
        onApplicationCreated: () {
          _showSnackBar('Loan application submitted successfully', Colors.green);
        },
      ),
    );
  }

  void _showLoanDetails(String loanId) {
    final loan = _loans.firstWhere((l) => l['id'].toString() == loanId);
    showDialog(
      context: context,
      builder: (dialogContext) => LoanDetailsModal(loan: loan),
    );
  }

  void _showApprovalModal(String loanId) {
    final loan = _loans.firstWhere((l) => l['id'].toString() == loanId);
    setState(() {
      _selectedLoan = loan;
      _sourceAccountId = null;
      _showApprovalDialog = true;
    });
  }




  void _approveLoan() {
    if (_sourceAccountId == null) {
      _showSnackBar('Please select a source account', Colors.red);
      return;
    }

    setState(() {
      _showApprovalDialog = false;
      if (_selectedLoan != null) {
        final index = _loans.indexWhere((l) => l['id'] == _selectedLoan!['id']);
        if (index != -1) {
          _loans[index]['status'] = 'Disbursed';
          _filterLoans();
        }
      }
    });

    _showSnackBar('Loan approved and disbursed successfully', Colors.green);
  }

  void _rejectLoan(String loanId) {
    final index = _loans.indexWhere((l) => l['id'].toString() == loanId);
    if (index != -1) {
      setState(() {
        _loans[index]['status'] = 'Rejected';
        _filterLoans();
      });
      _showSnackBar('Loan rejected', Colors.orange);
    }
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

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  InputDecoration _buildDropdownDecoration() {
    return InputDecoration(
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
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

  @override
  Widget build(BuildContext context) {
    final paginatedLoans = _getPaginatedLoans();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 16),

          // Filters
          _buildFilters(),
          const SizedBox(height: 16),

          // Loans Table
          _buildLoansTable(paginatedLoans),

          // Approval modal (kept inline - no external partial)
          if (_showApprovalDialog) _buildApprovalModal(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Loan Applications',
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
                    ' / Loan Applications',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _showCreateLoanModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Loan Application'),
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

  Widget _buildFilters() {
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 520;
          final searchField = TextField(
            controller: _searchController,
            decoration: InputDecoration(
                hintText: 'Search by member name or loan ID...',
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
          );
          final statusDropdown = SizedBox(
            width: isNarrow ? double.infinity : 200,
            child: DropdownButtonFormField<String>(
              initialValue: _selectedStatus.isEmpty ? null : _selectedStatus,
              decoration: _buildDropdownDecoration(),
              hint: const Text(
                'All Status',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: '',
                  child: Text('All Status'),
                ),
                const DropdownMenuItem(
                  value: 'Pending',
                  child: Text('Pending'),
                ),
                const DropdownMenuItem(
                  value: 'Approved',
                  child: Text('Approved'),
                ),
                const DropdownMenuItem(
                  value: 'Disbursed',
                  child: Text('Disbursed'),
                ),
                const DropdownMenuItem(
                  value: 'Completed',
                  child: Text('Completed'),
                ),
                const DropdownMenuItem(
                  value: 'Rejected',
                  child: Text('Rejected'),
                ),
                const DropdownMenuItem(
                  value: 'Defaulted',
                  child: Text('Defaulted'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value ?? '';
                  _filterLoans();
                });
              },
            ),
          );
          return isNarrow
              ? Column(
                  children: [
                    searchField,
                    const SizedBox(height: 12),
                    statusDropdown,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 16),
                    statusDropdown,
                  ],
                );
        },
      ),
    );
  }

  Widget _buildLoansTable(List<Map<String, dynamic>> loans) {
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
              'Loan Applications',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Table
          if (loans.isEmpty)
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
                          Expanded(flex: 1, child: Text('Loan ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Product', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Total Payable', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Outstanding', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Applied Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...loans.map((loan) => Container(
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
                              '#${loan['id']}',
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
                              loan['member']['full_name'],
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
                              loan['product']['name'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Tsh ${_formatCurrency(loan['amount_requested'])}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Tsh ${_formatCurrency(loan['total_payable'])}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Tsh ${_formatCurrency(loan['outstanding_balance'])}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: loan['outstanding_balance'] > 0 
                                    ? Colors.red.shade700 
                                    : Colors.green.shade700,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildStatusBadge(loan['status']),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              _formatDate(loan['created_at']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildActionButtons(loan),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          
          // Pagination
          if (_filteredLoans.length > _itemsPerPage)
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
            'No loan applications found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start by creating a new loan application.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    
    switch (status) {
      case 'Pending':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange.shade700;
        icon = Icons.hourglass_empty;
        break;
      case 'Approved':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue.shade700;
        icon = Icons.thumb_up;
        break;
      case 'Disbursed':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green.shade700;
        icon = Icons.check_circle;
        break;
      case 'Completed':
        bgColor = Colors.purple.withValues(alpha: 0.1);
        textColor = Colors.purple.shade700;
        icon = Icons.done_all;
        break;
      case 'Rejected':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red.shade700;
        icon = Icons.cancel;
        break;
      case 'Defaulted':
        bgColor = Colors.grey.withValues(alpha: 0.2);
        textColor = Colors.grey.shade700;
        icon = Icons.warning;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey.shade700;
        icon = Icons.circle;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
            Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> loan) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        IconButton(
          onPressed: () => _showLoanDetails(loan['id'].toString()),
          icon: const Icon(Icons.visibility, size: 18, color: Color(0xFF2563EB)),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'View Details',
        ),
        if (loan['status'] == 'Pending') ...[
          const SizedBox(width: 4),
          IconButton(
            onPressed: () => _showApprovalModal(loan['id'].toString()),
            icon: const Icon(Icons.check, size: 18, color: Colors.green),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Approve',
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: () => _rejectLoan(loan['id'].toString()),
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Reject',
          ),
        ],
      ],
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredLoans.length;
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

  // Modals


  Widget _buildApprovalModal() {
    if (!_showApprovalDialog || _selectedLoan == null) return const SizedBox.shrink();

    final loan = _selectedLoan!;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check_circle, color: Colors.green, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Approve & Disburse Loan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Loan Info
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Member:', style: TextStyle(fontSize: 13)),
                      Text(loan['member']['full_name'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Amount:', style: TextStyle(fontSize: 13)),
                      Text('Tsh ${_formatCurrency(loan['amount_requested'])}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Product:', style: TextStyle(fontSize: 13)),
                      Text(loan['product']['name'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Source Account
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Disburse From Account', true),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: _sourceAccountId,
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
                    ..._assetAccounts.map((account) {
                      return DropdownMenuItem<String>(
                        value: account['id'].toString(),
                        child: Text('${account['account_code']} - ${account['account_name']}'),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sourceAccountId = value;
                    });
                  },
                ),
                const SizedBox(height: 4),
                const Text(
                  'Which account will fund this loan?',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showApprovalDialog = false;
                    });
                  },
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _approveLoan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 18),
                      SizedBox(width: 8),
                      Text('Approve & Disburse'),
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


}
