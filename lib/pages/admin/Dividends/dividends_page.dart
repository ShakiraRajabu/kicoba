// lib/pages/admin/dividends_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DividendsPage extends StatefulWidget {
  const DividendsPage({super.key});

  @override
  State<DividendsPage> createState() => _DividendsPageState();
}

class _DividendsPageState extends State<DividendsPage> {
  // Filters
  String? _selectedCycleId;
  String? _selectedStatus;
  final TextEditingController _searchController = TextEditingController();
  
  // Modal state
  
  // Mock data
  List<Map<String, dynamic>> _cycles = [];
  List<Map<String, dynamic>> _dividends = [];
  List<Map<String, dynamic>> _filteredDividends = [];
  Map<String, dynamic>? _profitBreakdown;
  Map<String, dynamic>? _overallProfit;
  Map<String, dynamic>? _selectedCycle;
  
  // Pagination
  int _currentPage = 1;
  final int _perPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterDividends);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterDividends);
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Mock cycles
    _cycles = [
      {
        'id': '1',
        'name': 'Cycle 1 - Q1 2026',
        'start_date': DateTime(2026, 1, 1),
        'end_date': DateTime(2026, 3, 31),
        'has_dividends': true,
        'is_completed': true,
      },
      {
        'id': '2',
        'name': 'Cycle 2 - Q2 2026',
        'start_date': DateTime(2026, 4, 1),
        'end_date': DateTime(2026, 6, 30),
        'has_dividends': false,
        'is_completed': false,
      },
      {
        'id': '3',
        'name': 'Cycle 3 - Q3 2026',
        'start_date': DateTime(2026, 7, 1),
        'end_date': DateTime(2026, 9, 30),
        'has_dividends': false,
        'is_completed': false,
      },
    ];

    // Mock overall profit
    _overallProfit = {
      'total_income': 125000000,
      'total_loan_interest': 8500000,
      'total_service_fees': 3200000,
      'total_expenses': 28000000,
      'net_profit': 97000000,
    };

    // Mock profit breakdown for selected cycle
    _profitBreakdown = {
      'income': 45000000,
      'contribution_count': 156,
      'expenses': 12000000,
      'expense_count': 24,
      'profit': 33000000,
      'total_dividends_declared': 33000000,
      'total_dividends_paid': 15000000,
      'total_dividends_pending': 18000000,
    };

    // Mock dividends
    _dividends = List.generate(25, (index) {
      final statuses = ['Pending', 'Requested', 'Paid'];
      final names = [
        'John Doe', 'Jane Smith', 'Michael Brown', 'Sarah Wilson',
        'David Kim', 'Emily Davis', 'Robert Taylor', 'Lisa Anderson'
      ];
      
      return {
        'id': index + 1,
        'member_id': index + 1,
        'member_name': names[index % names.length],
        'cycle_name': 'Cycle 1 - Q1 2026',
        'total_shares_at_close': 5000.0 + (index * 250),
        'dividend_amount': 100000 + (index * 25000),
        'payout_status': statuses[index % 3],
        'payout_date': statuses[index % 3] == 'Paid' 
            ? DateTime.now().subtract(Duration(days: index * 3))
            : null,
      };
    });

    _filterDividends();
  }

  void _filterDividends() {
    final query = _searchController.text.toLowerCase().trim();
    
    _filteredDividends = _dividends.where((dividend) {
      // Search filter
      bool matchesSearch = true;
      if (query.isNotEmpty) {
        final memberName = dividend['member_name'].toLowerCase();
        matchesSearch = memberName.contains(query);
      }
      
      // Cycle filter
      bool matchesCycle = true;
      if (_selectedCycleId != null && _selectedCycleId!.isNotEmpty) {
        // In real app, filter by cycle_id
        matchesCycle = dividend['cycle_name'].contains('Cycle 1');
      }
      
      // Status filter
      bool matchesStatus = true;
      if (_selectedStatus != null && _selectedStatus!.isNotEmpty) {
        matchesStatus = dividend['payout_status'] == _selectedStatus;
      }
      
      return matchesSearch && matchesCycle && matchesStatus;
    }).toList();
    
    _totalPages = (_filteredDividends.length / _perPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedDividends() {
    final start = (_currentPage - 1) * _perPage;
    final end = start + _perPage;
    return _filteredDividends.sublist(
      start,
      end > _filteredDividends.length ? _filteredDividends.length : end,
    );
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

  // Accepts num so both int and double values format safely
  // (prevents "double is not a subtype of int" runtime crashes).
  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedDividends = _getPaginatedDividends();

    return LayoutBuilder(builder: (context, constraints) {
      final bool isNarrow = constraints.maxWidth < 900;

      // Wide screens: controls beside the table. Narrow screens: everything
      // stacks vertically so nothing overflows horizontally.
      final Widget mainContent = isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildControlsPanel(),
                const SizedBox(height: 16),
                _buildDividendsTable(paginatedDividends),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column - Controls
                Expanded(
                  flex: 4,
                  child: _buildControlsPanel(),
                ),
                const SizedBox(width: 16),

                // Right Column - Dividends Table
                Expanded(
                  flex: 6,
                  child: _buildDividendsTable(paginatedDividends),
                ),
              ],
            );

      // Everything scrolls so tall content never overflows vertically.
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            _buildPageHeader(),
            const SizedBox(height: 16),

            // Main Content
            mainContent,
          ],
        ),
      );
    });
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dividends',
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
                ' / Dividends',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlsPanel() {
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
              'Dividends Controls',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Overall Vicoba Profit
                _buildOverallProfitCard(),
                const SizedBox(height: 16),
                
                // Cycle Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Select Cycle', true),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCycleId,
                      decoration: _buildDropdownDecoration(),
                      hint: const Text(
                        '-- Choose a Cycle --',
                        style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('-- Choose a Cycle --'),
                        ),
                        ..._cycles.map((cycle) {
                          final label = cycle['has_dividends'] 
                              ? '${cycle['name']} ✓' 
                              : cycle['name'];
                          return DropdownMenuItem<String>(
                            value: cycle['id'],
                            child: Text(label),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCycleId = value;
                          _selectedCycle = _cycles.firstWhere(
                            (c) => c['id'] == value,
                            orElse: () => {},
                          );
                          _filterDividends();
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Cycle Info if selected
                if (_selectedCycle != null) _buildCycleInfo(),
                
                // Profit Breakdown if selected
                if (_selectedCycle != null && _profitBreakdown != null)
                  _buildProfitBreakdown(),
                
                // Status Filter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Status', false),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      decoration: _buildDropdownDecoration(),
                      hint: const Text(
                        'All Status',
                        style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      ),
                      items: const [
                        DropdownMenuItem<String>(
                          value: null,
                          child: Text('All Status'),
                        ),
                        DropdownMenuItem(
                          value: 'Pending',
                          child: Text('Pending'),
                        ),
                        DropdownMenuItem(
                          value: 'Requested',
                          child: Text('Requested'),
                        ),
                        DropdownMenuItem(
                          value: 'Paid',
                          child: Text('Paid'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value;
                          _filterDividends();
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Auto-Calculated Profit
                if (_selectedCycle != null && _profitBreakdown != null)
                  _buildAutoCalculatedProfit(),
                
                // Override Profit
                if (_selectedCycle != null && _profitBreakdown != null)
                  _buildOverrideProfit(),
                
                // Action Buttons
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallProfitCard() {
    if (_overallProfit == null) return const SizedBox.shrink();
    
    final items = [
      _buildProfitMiniCard(
        label: 'Total Contributions',
        value: 'TSh ${_formatCurrency(_overallProfit!['total_income'])}',
        valueColor: const Color(0xFF10B981),
      ),
      _buildProfitMiniCard(
        label: 'Loan Interest',
        value: 'TSh ${_formatCurrency(_overallProfit!['total_loan_interest'])}',
        valueColor: const Color(0xFF2563EB),
      ),
      _buildProfitMiniCard(
        label: 'Service Fees',
        value: 'TSh ${_formatCurrency(_overallProfit!['total_service_fees'])}',
        valueColor: const Color(0xFF2563EB),
      ),
      _buildProfitMiniCard(
        label: 'Total Expenses',
        value: 'TSh ${_formatCurrency(_overallProfit!['total_expenses'])}',
        valueColor: const Color(0xFFEF4444),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF2563EB),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFEFF6FF),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, size: 18, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              const Text(
                'Overall Vicoba Profit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 2x2 grid on narrow panels, single row on wide ones — prevents
          // the four mini cards from overflowing.
          LayoutBuilder(builder: (context, constraints) {
            final bool isNarrow = constraints.maxWidth < 420;
            if (isNarrow) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: items[0]),
                      const SizedBox(width: 4),
                      Expanded(child: items[1]),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: items[2]),
                      const SizedBox(width: 4),
                      Expanded(child: items[3]),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: items[i]),
                ],
              ],
            );
          }),
          const Divider(height: 16, color: Color(0xFFE2E8F0)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.trending_up, size: 18, color: Color(0xFF2563EB)),
                  const SizedBox(width: 8),
                  const Text(
                    'Net Profit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'TSh ${_formatCurrency(_overallProfit!['net_profit'])}',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _overallProfit!['net_profit'] >= 0 
                          ? const Color(0xFF10B981) 
                          : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfitMiniCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleInfo() {
    if (_selectedCycle == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _selectedCycle!['has_dividends'] 
                    ? Icons.check_circle 
                    : Icons.hourglass_empty,
                size: 16,
                color: _selectedCycle!['has_dividends'] 
                    ? const Color(0xFF10B981) 
                    : const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Cycle Status: ${_selectedCycle!['has_dividends'] ? "✓ Dividends Calculated" : "Pending"}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Period: ${DateFormat('MMM d').format(_selectedCycle!['start_date'])} - ${DateFormat('MMM d, yyyy').format(_selectedCycle!['end_date'])}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitBreakdown() {
    if (_profitBreakdown == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF10B981),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFF0FDF4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, size: 18, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              const Text(
                'Profit Summary',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Income
          Row(
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_downward, size: 14, color: Color(0xFF10B981)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Total Income (${_profitBreakdown!['contribution_count']} contributions)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TSh ${_formatCurrency(_profitBreakdown!['income'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Expenses
          Row(
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_upward, size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Total Expenses (${_profitBreakdown!['expense_count']} expenses)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TSh ${_formatCurrency(_profitBreakdown!['expenses'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 12, color: Color(0xFFE2E8F0)),
          // Net Profit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, size: 14, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  const Text(
                    'Net Profit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TSh ${_formatCurrency(_profitBreakdown!['profit'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          // Dividends Distribution
          if (_profitBreakdown!['total_dividends_declared'] > 0) ...[
            const Divider(height: 12, color: Color(0xFFE2E8F0)),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dividends Distribution',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Declared', style: TextStyle(fontSize: 12)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'TSh ${_formatCurrency(_profitBreakdown!['total_dividends_declared'])}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Paid', style: TextStyle(fontSize: 12, color: Color(0xFF10B981))),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'TSh ${_formatCurrency(_profitBreakdown!['total_dividends_paid'])}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pending', style: TextStyle(fontSize: 12, color: Color(0xFFF59E0B))),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'TSh ${_formatCurrency(_profitBreakdown!['total_dividends_pending'])}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAutoCalculatedProfit() {
    if (_profitBreakdown == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Auto-Calculated Profit',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Contributions Income:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TSh ${_formatCurrency(_profitBreakdown!['income'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Expenses:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '- TSh ${_formatCurrency(_profitBreakdown!['expenses'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 8, color: Color(0xFFE2E8F0)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net Profit:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'TSh ${_formatCurrency(_profitBreakdown!['profit'])}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverrideProfit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Override Profit (Optional)', false),
        const SizedBox(height: 4),
        TextField(
          decoration: _buildInputDecoration('Leave blank to use auto-calculated profit'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 4),
        const Text(
          'Only enter a value if you need to adjust the auto-calculated profit (e.g., for external income or corrections)',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final hasDividends = _selectedCycle != null && (_selectedCycle!['has_dividends'] ?? false);
    final hasPendingPayouts = _profitBreakdown != null && (_profitBreakdown!['total_dividends_pending'] ?? 0) > 0;
    
    return Column(
      children: [
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // Calculate Button
            ElevatedButton.icon(
              onPressed: (_selectedCycleId != null && !hasDividends) 
                  ? () {
                      Future.delayed(const Duration(seconds: 1), () {
                        if (!mounted) return;
                        setState(() {
                          if (_selectedCycle != null) {
                            _selectedCycle!['has_dividends'] = true;
                          }
                          _showSnackBar('Dividends calculated successfully', Colors.green);
                        });
                      });
                    }
                  : null,
              icon: const Icon(Icons.calculate, size: 18),
              label: const Text('Calculate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            
            // Payout All Button
            ElevatedButton.icon(
              onPressed: (_selectedCycleId != null && hasPendingPayouts)
                  ? () {
                      Future.delayed(const Duration(seconds: 1), () {
                        if (!mounted) return;
                        _showSnackBar('All pending dividends paid successfully', Colors.green);
                      });
                    }
                  : null,
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Payout All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            
            // Reverse Button
            OutlinedButton.icon(
              onPressed: (_selectedCycleId != null && hasDividends)
                  ? _openReverseModal
                  : null,
              icon: const Icon(Icons.undo, size: 18),
              label: const Text('Reverse'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                side: const BorderSide(color: Colors.red),
              ),
            ),
            
            // Recalculate Button
            OutlinedButton.icon(
              onPressed: (_selectedCycleId != null && hasDividends)
                  ? _openRecalcModal
                  : null,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Recalc'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFF59E0B),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                side: const BorderSide(color: Color(0xFFF59E0B)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDividendsTable(List<Map<String, dynamic>> dividends) {
    final pendingCount = _filteredDividends.where((d) => d['payout_status'] == 'Pending').length;
    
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
          // Header with Search and Export
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'All Dividends',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search member...',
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
                      OutlinedButton.icon(
                        onPressed: () {
                          _showSnackBar('CSV export started', Colors.blue);
                        },
                        icon: const Icon(Icons.file_download, size: 18),
                        label: const Text('Export CSV'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Summary Badges
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Total: ${_filteredDividends.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Pending: $pendingCount',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Table
          if (dividends.isEmpty)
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
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: const [
                          Expanded(flex: 2, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Cycle', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Shares', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.only(right: 16),
                              child: Text('Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            ),
                          ),
                          Expanded(flex: 2, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Payout Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...dividends.map((dividend) => Container(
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
                          // Member
                          Expanded(
                            flex: 2,
                            child: Text(
                              dividend['member_name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          // Cycle
                          Expanded(
                            flex: 2,
                            child: Text(
                              dividend['cycle_name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          // Shares
                          Expanded(
                            flex: 2,
                            child: Text(
                              _formatCurrency(dividend['total_shares_at_close']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          // Amount
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'TSh ${_formatCurrency(dividend['dividend_amount'])}',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Status
                          Expanded(
                            flex: 2,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: _buildStatusBadge(dividend['payout_status']),
                            ),
                          ),
                          // Payout Date
                          Expanded(
                            flex: 2,
                            child: Text(
                              dividend['payout_date'] != null
                                  ? DateFormat('dd/MM/yyyy').format(dividend['payout_date'])
                                  : '-',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          // Action
                          Expanded(
                            flex: 1,
                            child: _buildActionButton(dividend),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          
          // Pagination
          if (_filteredDividends.length > _perPage)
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
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No dividends found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a cycle and calculate dividends to get started.',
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
      case 'Paid':
        bgColor = const Color(0xFF10B981);
        textColor = Colors.white;
        icon = Icons.check_circle;
        break;
      case 'Requested':
        bgColor = const Color(0xFF2563EB);
        textColor = Colors.white;
        icon = Icons.pending;
        break;
      case 'Pending':
      default:
        bgColor = const Color(0xFFF59E0B);
        textColor = Colors.white;
        icon = Icons.hourglass_empty;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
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
    );
  }

  Widget _buildActionButton(Map<String, dynamic> dividend) {
    if (dividend['payout_status'] == 'Paid') {
      return const Text(
        '—',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Color(0xFF94A3B8),
        ),
      );
    }
    
    return ElevatedButton(
      onPressed: () {
        Future.delayed(const Duration(seconds: 1), () {
          if (!mounted) return;
          setState(() {
            dividend['payout_status'] = 'Paid';
            dividend['payout_date'] = DateTime.now();
            _showSnackBar('Dividend paid successfully', Colors.green);
            _filterDividends();
          });
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        minimumSize: const Size(0, 30),
      ),
      child: const Text(
        'Pay',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredDividends.length;
    final start = (_currentPage - 1) * _perPage + 1;
    final end = start + _perPage - 1 > totalItems ? totalItems : start + _perPage - 1;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Showing $start to $end of $totalItems entries',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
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

  // Modals — opened through showDialog (Dialog has no visible/onDismiss
  // parameters in Flutter; those were web-style props).
  void _openReverseModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 450),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Confirm Reverse Declaration',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to reverse the dividend declaration for the selected cycle? This will create a reversal journal and remove the dividend records for that cycle.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This action is irreversible unless you recreate the dividends.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.pop(dialogContext);
                      setState(() {
                        if (_selectedCycle != null) {
                          _selectedCycle!['has_dividends'] = false;
                        }
                      });
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Dividends reversed successfully'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Confirm Reverse'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openRecalcModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 550),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.refresh,
                    size: 24,
                    color: Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Reverse and Recalculate Dividends',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Current calculation info
              if (_profitBreakdown != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Calculation for: ${_selectedCycle?['name'] ?? 'Selected Cycle'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Contributions:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'TSh ${_formatCurrency(_profitBreakdown!['income'])}',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Expenses:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'TSh ${_formatCurrency(_profitBreakdown!['expenses'])}',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFEF4444),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Current Profit:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'TSh ${_formatCurrency(_profitBreakdown!['profit'])}',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Warning
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning, size: 18, color: Color(0xFFF59E0B)),
                        SizedBox(width: 8),
                        Text(
                          'Warning:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This will:',
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Reverse all existing dividend declarations\n• Recalculate dividends using the new profit amount\n• Cannot be undone (unless no payouts made yet)',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // New profit amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.attach_money, size: 16, color: Color(0xFF64748B)),
                      const SizedBox(width: 8),
                      const Text(
                        'New Profit Amount (TSh)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    decoration: _buildInputDecoration('Enter new profit amount'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Leave blank to use auto-calculated profit (TSh ${_formatCurrency(_profitBreakdown?['profit'] ?? 0)}), or enter a custom amount',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.pop(dialogContext);
                      setState(() {
                        if (_selectedCycle != null) {
                          _selectedCycle!['has_dividends'] = true;
                        }
                      });
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Dividends recalculated successfully'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Reverse & Recalculate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper methods
  Widget _buildLabel(String text, bool required) {
    return Row(
      mainAxisSize: MainAxisSize.min,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      isDense: true,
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
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }
}