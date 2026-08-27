// lib/pages/admin/Loans/loan_products/loan_products_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_product_modal.dart';
import 'delete_product_modal.dart';
import 'edit_product_modal.dart';

class LoanProductsPage extends StatefulWidget {
  const LoanProductsPage({super.key});

  @override
  State<LoanProductsPage> createState() => _LoanProductsPageState();
}

class _LoanProductsPageState extends State<LoanProductsPage> {
  // Search controller
  final TextEditingController _searchController = TextEditingController();
  
  // Mock products data
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  
  // Stats
  bool _showStats = false;
  int _totalProducts = 0;
  int _activeProducts = 0;
  int _totalLoans = 0;
  int _activeLoans = 0;
  
  // Form controllers (kept for disposal)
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
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProducts);
    _searchController.dispose();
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

  void _loadMockData() {
    _products = [
      {
        'id': '1',
        'name': 'Emergency Loan',
        'interest_rate': 10.0,
        'duration_term': 6,
        'duration_unit': 'months',
        'repayment_schedule': 'equal_installment',
        'min_amount': 100000,
        'max_amount': 1000000,
        'service_fee': 10000,
        'service_fee_percentage': 2.0,
        'penalty_rate': 5.0,
        'grace_period': 7,
        'is_active': true,
        'loans_count': 45,
        'description': 'Quick loans for emergency situations',
      },
      {
        'id': '2',
        'name': 'Business Loan',
        'interest_rate': 12.5,
        'duration_term': 12,
        'duration_unit': 'months',
        'repayment_schedule': 'reducing_balance',
        'min_amount': 500000,
        'max_amount': 5000000,
        'service_fee': 25000,
        'service_fee_percentage': 1.5,
        'penalty_rate': 3.0,
        'grace_period': 5,
        'is_active': true,
        'loans_count': 28,
        'description': 'Loans for business expansion and working capital',
      },
      {
        'id': '3',
        'name': 'Education Loan',
        'interest_rate': 8.0,
        'duration_term': 24,
        'duration_unit': 'months',
        'repayment_schedule': 'equal_installment',
        'min_amount': 200000,
        'max_amount': 3000000,
        'service_fee': 15000,
        'service_fee_percentage': 1.0,
        'penalty_rate': 4.0,
        'grace_period': 10,
        'is_active': false,
        'loans_count': 12,
        'description': 'Loans for educational expenses and tuition fees',
      },
      {
        'id': '4',
        'name': 'Agricultural Loan',
        'interest_rate': 9.5,
        'duration_term': 18,
        'duration_unit': 'months',
        'repayment_schedule': 'balloon',
        'min_amount': 300000,
        'max_amount': 2000000,
        'service_fee': 20000,
        'service_fee_percentage': 1.8,
        'penalty_rate': 6.0,
        'grace_period': 15,
        'is_active': true,
        'loans_count': 18,
        'description': 'Loans for agricultural activities and farming',
      },
    ];

    _updateStats();
    _filterProducts();
  }

  void _updateStats() {
    _totalProducts = _products.length;
    _activeProducts = _products.where((p) => p['is_active'] == true).length;
    _totalLoans = _products.fold<int>(0, (sum, p) => sum + (p['loans_count'] as int? ?? 0));
    _activeLoans = _products
        .where((p) => p['is_active'] == true)
        .fold<int>(0, (sum, p) => sum + (p['loans_count'] as int? ?? 0));
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products.where((product) {
        return product['name'].toLowerCase().contains(query) ||
               (product['description']?.toLowerCase() ?? '').contains(query);
      }).toList();
    }
    
    _totalPages = (_filteredProducts.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedProducts() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredProducts.sublist(
      start,
      end > _filteredProducts.length ? _filteredProducts.length : end,
    );
  }

  void _showCreateProductModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => CreateProductModal(
        onProductCreated: () {
          _showSnackBar('Product created successfully', Colors.green);
        },
      ),
    );
  }

  void _showEditProductModal(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (dialogContext) => EditProductModal(
        product: product,
        onProductUpdated: () {
          _showSnackBar('Product updated successfully', Colors.green);
        },
      ),
    );
  }

  void _showDeleteProductModal(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (dialogContext) => DeleteProductModal(
        product: product,
        onProductDeleted: () {
          setState(() {
            _products.removeWhere((p) => p['id'] == product['id']);
            _updateStats();
            _filterProducts();
          });
          _showSnackBar('Product deleted successfully', Colors.green);
        },
      ),
    );
  }






  void _toggleProductStatus(String productId) {
    final index = _products.indexWhere((p) => p['id'] == productId);
    if (index != -1) {
      setState(() {
        _products[index]['is_active'] = !_products[index]['is_active'];
        _updateStats();
        _filterProducts();
      });
      final status = _products[index]['is_active'] ? 'activated' : 'deactivated';
      _showSnackBar('Product $status successfully', Colors.green);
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

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0');
    return formatter.format(amount);
  }

  String _getDurationLabel(Map<String, dynamic> product) {
    final term = product['duration_term'] ?? 0;
    final unit = product['duration_unit'] ?? 'months';
    return '$term $unit';
  }

  String _getScheduleLabel(String schedule) {
    switch (schedule) {
      case 'equal_installment':
        return 'Equal Installment';
      case 'balloon':
        return 'Balloon Payment';
      case 'reducing_balance':
        return 'Reducing Balance';
      default:
        return schedule;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paginatedProducts = _getPaginatedProducts();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 16),

          // Stats Cards
          if (_showStats) _buildStatsCards(),
          const SizedBox(height: 16),

          // Products Table
          _buildProductsTable(paginatedProducts),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Loan Products Management',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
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
                        ' / Loan Products',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _showStats = !_showStats;
                  });
                },
                icon: Icon(
                  _showStats ? Icons.bar_chart : Icons.bar_chart_outlined,
                  color: const Color(0xFF2563EB),
                ),
                tooltip: 'Toggle Stats',
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _showCreateProductModal,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add New Product'),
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
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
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
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.inventory_2,
              title: 'Total Products',
              value: '$_totalProducts',
              subtitle: 'All',
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.check_circle,
              title: 'Active Products',
              value: '$_activeProducts',
              subtitle: 'Active',
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.attach_money,
              title: 'Total Loans',
              value: '$_totalLoans',
              subtitle: 'All',
              color: Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.business_center,
              title: 'Active Loans',
              value: '$_activeLoans',
              subtitle: 'Ongoing',
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTable(List<Map<String, dynamic>> products) {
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
          // Table Header with Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                const Text(
                  'All Loan Products',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name or description...',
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
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Table
          if (products.isEmpty)
            _buildEmptyState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 950,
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
                          Expanded(flex: 2, child: Text('Product Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Interest Rate', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Duration', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Schedule', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Amount Range', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Total Loans', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...products.map((product) => Container(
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
                            flex: 2,
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.inventory_2,
                                    size: 16,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    product['name'],
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${product['interest_rate']}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              _getDurationLabel(product),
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
                                _getScheduleLabel(product['repayment_schedule']),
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
                            flex: 2,
                            child: Text(
                              'Tsh ${_formatCurrency(product['min_amount'])} - ${_formatCurrency(product['max_amount'])}',
                              style: const TextStyle(
                                fontSize: 11,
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
                                '${product['loans_count'] ?? 0} loans',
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
                            child: _buildStatusBadge(product),
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildActionButtons(product),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          
          // Pagination
          if (_filteredProducts.length > _itemsPerPage)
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
              Icons.inventory_2_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No loan products found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get started by creating your first loan product.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(Map<String, dynamic> product) {
    final isActive = product['is_active'] ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive 
            ? Colors.green.withValues(alpha: 0.1) 
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 12,
              color: isActive ? Colors.green.shade700 : Colors.red.shade700,
            ),
            const SizedBox(width: 4),
            Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> product) {
    final isActive = product['is_active'] ?? false;
    
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        // Toggle Status
        IconButton(
          onPressed: () => _toggleProductStatus(product['id']),
          icon: Icon(
            isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
            size: 18,
            color: isActive ? Colors.orange : Colors.green,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: isActive ? 'Deactivate' : 'Activate',
        ),
        const SizedBox(width: 4),
        // Edit
        IconButton(
          onPressed: () => _showEditProductModal(product),
          icon: const Icon(Icons.edit, size: 18, color: Color(0xFF2563EB)),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'Edit',
        ),
        const SizedBox(width: 4),
        // More options
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditProductModal(product);
            } else if (value == 'delete') {
              _showDeleteProductModal(product);
            }
          },
          icon: const Icon(Icons.more_horiz, size: 18, color: Color(0xFF94A3B8)),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16, color: Color(0xFF2563EB)),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredProducts.length;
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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






}
