// lib/pages/admin/Contributions/contributions_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_contribution_modal.dart';
import 'edit_contribution_modal.dart';
import 'delete_contribution_modal.dart';

class ContributionsPage extends StatefulWidget {
  const ContributionsPage({super.key});

  @override
  State<ContributionsPage> createState() => _ContributionsPageState();
}

class _ContributionsPageState extends State<ContributionsPage> {
  // Search and filters
  final TextEditingController _searchController = TextEditingController();
  String _selectedTypeFilter = '';
  String _selectedStatusFilter = '';
  
  // Data lists
  List<Map<String, dynamic>> _contributions = [];
  List<Map<String, dynamic>> _filteredContributions = [];
  List<Map<String, dynamic>> _contributionTypes = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _paymentMethods = [];
  List<Map<String, dynamic>> _cycles = [];
  
  // Stats
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _typeBreakdown = [];
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;
  int _totalRecords = 0;
  int _firstItem = 0;
  int _lastItem = 0;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterContributions);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterContributions);
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Load mock members
    _members = List.generate(15, (index) {
      final names = [
        'John Doe', 'Jane Smith', 'Michael Brown', 'Sarah Wilson',
        'David Kim', 'Emily Davis', 'Robert Taylor', 'Lisa Anderson',
        'James Martin', 'Mary Johnson', 'William Moore', 'Patricia Lee',
        'Charles Clark', 'Barbara Wright', 'Thomas King'
      ];
      return {
        'id': index + 1,
        'name': names[index % names.length],
        'member_number': 'MBR-2024-${(index + 1).toString().padLeft(3, '0')}',
        'email': '${names[index % names.length].toLowerCase().replaceAll(' ', '.')}@example.com',
      };
    });

    // Load contribution types
    _contributionTypes = [
      {'id': '1', 'name': 'Monthly Savings', 'amount_per_unit': 50000},
      {'id': '2', 'name': 'Share Capital', 'amount_per_unit': 100000},
      {'id': '3', 'name': 'Emergency Fund', 'amount_per_unit': 25000},
      {'id': '4', 'name': 'Welfare Contribution', 'amount_per_unit': 30000},
    ];

    // Load payment methods
    _paymentMethods = [
      {'id': '1', 'method_name': 'Cash'},
      {'id': '2', 'method_name': 'Bank Transfer'},
      {'id': '3', 'method_name': 'Mobile Money'},
    ];

    // Load cycles
    _cycles = [
      {'id': '1', 'name': 'Cycle 1 - Q1 2026'},
      {'id': '2', 'name': 'Cycle 2 - Q2 2026'},
    ];

    // Load contributions
    _contributions = List.generate(30, (index) {
      final member = _members[index % _members.length];
      final type = _contributionTypes[index % _contributionTypes.length];
      final method = _paymentMethods[index % _paymentMethods.length];
      final cycle = _cycles[index % _cycles.length];
      final isPaid = index % 3 != 0;
      final amount = type['amount_per_unit'] * ((index % 5) + 1);
      
      return {
        'id': index + 1,
        'member': member,
        'type': type,
        'cycle': cycle,
        'amount': amount.toDouble(),
        'payment_method': method,
        'payment_date': isPaid 
            ? DateTime.now().subtract(Duration(days: index * 2))
            : null,
        'status': isPaid ? 'Paid' : 'Pending',
        'member_id': member['id'],
      };
    });

    _calculateStats();
    _filterContributions();
  }

  void _calculateStats() {
    final paidContributions = _contributions.where((c) => c['status'] == 'Paid').toList();
    final pendingContributions = _contributions.where((c) => c['status'] == 'Pending').toList();
    
    _stats = {
      'total_amount': _contributions.fold<double>(0, (sum, c) => sum + (c['amount'] as double)),
      'paid_count': paidContributions.length,
      'pending_count': pendingContributions.length,
      'total_members': _members.length,
    };

    _typeBreakdown = _contributionTypes.map((type) {
      final paidForType = _contributions.where(
        (c) => c['type']['id'] == type['id'] && c['status'] == 'Paid'
      ).toList();
      final total = paidForType.fold<double>(0, (sum, c) => sum + (c['amount'] as double));
      return {
        'name': type['name'],
        'paid_total': total,
      };
    }).toList();
  }

  void _filterContributions() {
    final query = _searchController.text.toLowerCase().trim();
    
    _filteredContributions = _contributions.where((contribution) {
      bool matchesSearch = true;
      if (query.isNotEmpty) {
        final memberName = contribution['member']['name'].toLowerCase();
        matchesSearch = memberName.contains(query);
      }
      
      bool matchesType = true;
      if (_selectedTypeFilter.isNotEmpty) {
        matchesType = contribution['type']['id'] == _selectedTypeFilter;
      }
      
      bool matchesStatus = true;
      if (_selectedStatusFilter.isNotEmpty) {
        matchesStatus = contribution['status'].toLowerCase() == _selectedStatusFilter.toLowerCase();
      }
      
      return matchesSearch && matchesType && matchesStatus;
    }).toList();
    
    _totalRecords = _filteredContributions.length;
    _totalPages = (_filteredContributions.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    
    _firstItem = _filteredContributions.isEmpty ? 0 : (_currentPage - 1) * _itemsPerPage + 1;
    _lastItem = _filteredContributions.isEmpty ? 0 : 
        (_currentPage * _itemsPerPage > _filteredContributions.length 
            ? _filteredContributions.length 
            : _currentPage * _itemsPerPage);
    
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedContributions() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredContributions.sublist(
      start,
      end > _filteredContributions.length ? _filteredContributions.length : end,
    );
  }

  void _showCreateContributionModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateContributionModal(
        members: _members,
        contributionTypes: _contributionTypes,
        paymentMethods: _paymentMethods,
        cycles: _cycles,
        onContributionCreated: () => _loadMockData(),
      ),
    );
  }

  void _showEditContributionModal(Map<String, dynamic> contribution) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditContributionModal(
        contribution: contribution,
        members: _members,
        contributionTypes: _contributionTypes,
        paymentMethods: _paymentMethods,
        cycles: _cycles,
        onContributionUpdated: () => _loadMockData(),
      ),
    );
  }

  void _showDeleteContributionModal(Map<String, dynamic> contribution) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteContributionModal(
        contribution: contribution,
        onContributionDeleted: () => _loadMockData(),
      ),
    );
  }

  void _viewMember(String memberId) {
    // Navigate to member contributions page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => MemberContributionsPage(memberId: int.parse(memberId))));
    _showSnackBar('View member: $memberId', Colors.blue);
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedTypeFilter = '';
      _selectedStatusFilter = '';
      _filterContributions();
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

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0');
    return formatter.format(amount);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('d MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedContributions = _getPaginatedContributions();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            _buildPageHeader(),
            const SizedBox(height: 16),
            
            // Main Content Row
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column - Stats and Filters
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        _buildStatsCard(),
                        const SizedBox(height: 12),
                        _buildFiltersCard(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Right Column - Contributions Table
                  Expanded(
                    flex: 8,
                    child: _buildContributionsTable(paginatedContributions),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contributions',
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
                          style: TextStyle(fontSize: 13, color: Color(0xFF2563EB)),
                        ),
                      ),
                      const Text(
                        ' / Contributions',
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _showCreateContributionModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Contribution'),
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

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overview',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          
          // Total Contributions
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Contributions',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                  Text(
                    '${_formatCurrency(_stats['total_amount'] ?? 0)} TZS',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: 1.0,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  minHeight: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Stats Grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Paid Contributions',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_stats['paid_count'] ?? 0}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pending Contributions',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_stats['pending_count'] ?? 0}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Members',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_stats['total_members'] ?? 0}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Per Type (Paid Totals)',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Column(
                        children: _typeBreakdown.take(2).map((type) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  type['name'],
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                                Text(
                                  '${_formatCurrency(type['paid_total'])} TZS',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Filters',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          
          // Type Filter
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Type',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: _selectedTypeFilter.isEmpty ? null : _selectedTypeFilter,
                decoration: _buildDropdownDecoration(),
                hint: const Text(
                  'All contribution types',
                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('All contribution types'),
                  ),
                  ..._contributionTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type['id'].toString(),
                      child: Text(type['name']),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTypeFilter = value ?? '';
                    _filterContributions();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Status Filter
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Status',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: _selectedStatusFilter.isEmpty ? null : _selectedStatusFilter,
                decoration: _buildDropdownDecoration(),
                hint: const Text(
                  'All statuses',
                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                ),
                items: const [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text('All statuses'),
                  ),
                  DropdownMenuItem(
                    value: 'Paid',
                    child: Text('Paid'),
                  ),
                  DropdownMenuItem(
                    value: 'Pending',
                    child: Text('Pending'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedStatusFilter = value ?? '';
                    _filterContributions();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Reset Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _resetFilters,
              child: const Text('Reset search & filters'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContributionsTable(List<Map<String, dynamic>> contributions) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'All Contributions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(
                  width: 250,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search contributions...',
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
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
          if (contributions.isEmpty)
            _buildEmptyState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 800,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
                      child: Row(
                        children: const [
                          Expanded(flex: 1, child: Text('Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Cycle', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Method', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...contributions.map((contribution) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFFE2E8F0).withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              _formatDate(contribution['payment_date']),
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: const Color(0xFF2563EB),
                                  child: Text(
                                    contribution['member']['name'][0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        contribution['member']['name'],
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      Text(
                                        contribution['member']['member_number'],
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                contribution['type']['name'],
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2563EB),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                contribution['cycle']['name'],
                                style: const TextStyle(
                                  fontSize: 10,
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
                              '${_formatCurrency(contribution['amount'])} TZS',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              contribution['payment_method']['method_name'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildStatusBadge(contribution['status']),
                          ),
                          Expanded(
                            flex: 1,
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () => _viewMember(contribution['member_id'].toString()),
                                  icon: const Icon(Icons.visibility, size: 18, color: Color(0xFF64748B)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'View member',
                                ),
                                IconButton(
                                  onPressed: () => _showEditContributionModal(contribution),
                                  icon: const Icon(Icons.edit, size: 18, color: Color(0xFF2563EB)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Edit',
                                ),
                                IconButton(
                                  onPressed: () => _showDeleteContributionModal(contribution),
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
          if (_filteredContributions.isNotEmpty)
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
            'No contributions found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get started by creating a new contribution.',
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
    final isPaid = status == 'Paid';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid 
            ? Colors.green.withOpacity(0.1) 
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isPaid ? Colors.green.shade700 : Colors.orange.shade700,
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: const Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing $_firstItem to $_lastItem of $_totalRecords records',
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          Row(
            children: [
              IconButton(
                onPressed: _currentPage > 1 ? () {
                  setState(() {
                    _currentPage--;
                    _filterContributions();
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
                          _filterContributions();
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
                    _filterContributions();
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