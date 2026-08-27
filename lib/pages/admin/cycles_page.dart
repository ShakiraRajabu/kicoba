// lib/pages/admin/cycles_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CyclesPage extends StatefulWidget {
  const CyclesPage({super.key});

  @override
  State<CyclesPage> createState() => _CyclesPageState();
}

class _CyclesPageState extends State<CyclesPage> {
  // Search and filters
  final TextEditingController _searchController = TextEditingController();
  
  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isActive = false;
  bool _isEditing = false;
  String? _editingId;
  
  // Mock data
  List<Map<String, dynamic>> _cycles = [];
  List<Map<String, dynamic>> _filteredCycles = [];
  
  // Pagination
  int _currentPage = 1;
  final int _perPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterCycles);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterCycles);
    _searchController.dispose();
    _nameController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    _cycles = [
      {
        'id': '1',
        'name': 'Cycle 1 - Q1 2026',
        'start_date': DateTime(2026, 1, 1),
        'end_date': DateTime(2026, 3, 31),
        'status': 'Closed',
        'is_active': false,
        'dividend_calculated_at': DateTime(2026, 4, 5),
        'description': 'First quarter cycle',
      },
      {
        'id': '2',
        'name': 'Cycle 2 - Q2 2026',
        'start_date': DateTime(2026, 4, 1),
        'end_date': DateTime(2026, 6, 30),
        'status': 'Open',
        'is_active': true,
        'dividend_calculated_at': null,
        'description': 'Second quarter cycle',
      },
      {
        'id': '3',
        'name': 'Cycle 3 - Q3 2026',
        'start_date': DateTime(2026, 7, 1),
        'end_date': DateTime(2026, 9, 30),
        'status': 'Open',
        'is_active': false,
        'dividend_calculated_at': null,
        'description': 'Third quarter cycle',
      },
    ];
    _filterCycles();
  }

  void _filterCycles() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      _filteredCycles = List.from(_cycles);
    } else {
      _filteredCycles = _cycles.where((cycle) {
        return cycle['name'].toLowerCase().contains(query) ||
               cycle['description'].toLowerCase().contains(query);
      }).toList();
    }
    
    _totalPages = (_filteredCycles.length / _perPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedCycles() {
    final start = (_currentPage - 1) * _perPage;
    final end = start + _perPage;
    return _filteredCycles.sublist(
      start,
      end > _filteredCycles.length ? _filteredCycles.length : end,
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

  void _openCreateModal() {
    _isEditing = false;
    _editingId = null;
    _nameController.clear();
    _startDateController.clear();
    _endDateController.clear();
    _descriptionController.clear();
    _isActive = false;
    _showCycleDialog();
  }

  void _openEditModal(Map<String, dynamic> cycle) {
    _isEditing = true;
    _editingId = cycle['id'];
    _nameController.text = cycle['name'];
    _startDateController.text = DateFormat('yyyy-MM-dd').format(cycle['start_date']);
    _endDateController.text = DateFormat('yyyy-MM-dd').format(cycle['end_date']);
    _descriptionController.text = cycle['description'] ?? '';
    _isActive = cycle['is_active'];
    _showCycleDialog();
  }

  void _saveCycle(BuildContext dialogContext) {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter a cycle name', Colors.red);
      return;
    }
    if (_startDateController.text.trim().isEmpty) {
      _showSnackBar('Please select a start date', Colors.red);
      return;
    }
    if (_endDateController.text.trim().isEmpty) {
      _showSnackBar('Please select an end date', Colors.red);
      return;
    }

    final newCycle = {
      'id': _isEditing ? _editingId : (DateTime.now().millisecondsSinceEpoch.toString()),
      'name': _nameController.text.trim(),
      'start_date': DateTime.parse(_startDateController.text),
      'end_date': DateTime.parse(_endDateController.text),
      'status': 'Open',
      'is_active': _isActive,
      'dividend_calculated_at': null,
      'description': _descriptionController.text.trim(),
    };

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(dialogContext);

    setState(() {
      if (_isEditing) {
        final index = _cycles.indexWhere((c) => c['id'] == _editingId);
        if (index != -1) {
          _cycles[index] = newCycle;
        }
      } else {
        _cycles.insert(0, newCycle);
      }
      _filterCycles();
    });

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Cycle updated successfully' : 'Cycle created successfully',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _closeCycle(Map<String, dynamic> cycle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Cycle'),
        content: Text(
          'Are you sure you want to close "${cycle['name']}"? This will trigger dividend calculation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                final index = _cycles.indexWhere((c) => c['id'] == cycle['id']);
                if (index != -1) {
                  _cycles[index]['status'] = 'Closed';
                  _cycles[index]['dividend_calculated_at'] = DateTime.now();
                  _cycles[index]['is_active'] = false;
                }
                _filterCycles();
              });
              _showSnackBar('Cycle closed successfully', Colors.green);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Close Cycle'),
          ),
        ],
      ),
    );
  }

  void _deleteCycle(Map<String, dynamic> cycle) {
    if (cycle['status'] == 'Closed' || cycle['status'] == 'Completed' || cycle['status'] == 'Calculated') {
      _showSnackBar('Closed cycles cannot be deleted', Colors.red);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Cycle'),
        content: Text(
          'Are you sure you want to delete "${cycle['name']}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _cycles.removeWhere((c) => c['id'] == cycle['id']);
                _filterCycles();
              });
              _showSnackBar('Cycle deleted successfully', Colors.green);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _setActiveCycle(Map<String, dynamic> cycle) {
    if (cycle['status'] == 'Closed' || cycle['status'] == 'Completed' || cycle['status'] == 'Calculated') {
      _showSnackBar('Closed cycles cannot be set as active', Colors.red);
      return;
    }

    setState(() {
      // Deactivate all cycles
      for (var c in _cycles) {
        c['is_active'] = false;
      }
      // Activate selected cycle
      final index = _cycles.indexWhere((c) => c['id'] == cycle['id']);
      if (index != -1) {
        _cycles[index]['is_active'] = true;
      }
      _filterCycles();
    });
    _showSnackBar('Cycle set as active', Colors.green);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedCycles = _getPaginatedCycles();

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
          _buildCyclesTable(paginatedCycles),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vicoba Cycles',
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
                ' / Cycles',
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

  Widget _buildCyclesTable(List<Map<String, dynamic>> cycles) {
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
          // Header with Search and Actions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'All Cycles',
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
                        width: 220,
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search cycles...',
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
                      ElevatedButton.icon(
                        onPressed: _openCreateModal,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Cycle'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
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
          
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Table
          if (cycles.isEmpty)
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
                          Expanded(flex: 2, child: Text('Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Start', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('End', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Active', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 3, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...cycles.map((cycle) => Container(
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
                          // Name
                          Expanded(
                            flex: 2,
                            child: Text(
                              cycle['name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          // Start
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                DateFormat('yyyy-MM-dd').format(cycle['start_date']),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                          // End
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                DateFormat('yyyy-MM-dd').format(cycle['end_date']),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                          // Status
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: _buildStatusBadge(cycle),
                            ),
                          ),
                          // Active
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: _buildActiveBadge(cycle),
                            ),
                          ),
                          // Actions
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _buildActionButtons(cycle),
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
          if (_filteredCycles.length > _perPage)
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
              Icons.autorenew_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No cycles found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create your first Vicoba cycle to get started.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _openCreateModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add First Cycle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(Map<String, dynamic> cycle) {
    final displayStatus = ['Completed', 'Calculated'].contains(cycle['status']) 
        ? 'Closed' 
        : (cycle['status'] ?? 'Open');
    
    Color bgColor;
    Color textColor;
    
    switch (displayStatus) {
      case 'Closed':
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey.shade700;
        break;
      case 'Open':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green.shade700;
        break;
      default:
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue.shade700;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayStatus,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildActiveBadge(Map<String, dynamic> cycle) {
    final isClosed = ['Completed', 'Calculated'].contains(cycle['status']);
    final isActive = cycle['is_active'] && !isClosed;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive 
            ? Colors.green.withValues(alpha: 0.1) 
            : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.green.shade700 : Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> cycle) {
    final isClosed = ['Completed', 'Calculated'].contains(cycle['status']);
    final isOpen = (cycle['status'] ?? 'Open') == 'Open';
    final hasDividends = cycle['dividend_calculated_at'] != null;
    
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Close button (only for open cycles without dividends)
        if (isOpen && !hasDividends)
          OutlinedButton.icon(
            onPressed: () => _closeCycle(cycle),
            icon: const Icon(Icons.lock, size: 14),
            label: const Text('Close'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFF59E0B),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              side: const BorderSide(color: Color(0xFFF59E0B)),
              minimumSize: const Size(0, 28),
              textStyle: const TextStyle(fontSize: 11),
            ),
          ),
        
        // Edit button
        IconButton(
          onPressed: isClosed ? null : () => _openEditModal(cycle),
          icon: Icon(
            Icons.edit,
            size: 18,
            color: isClosed ? Colors.grey : const Color(0xFF2563EB),
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: isClosed ? 'Closed cycles cannot be edited' : 'Edit',
        ),
        
        // Delete button
        IconButton(
          onPressed: isClosed ? null : () => _deleteCycle(cycle),
          icon: Icon(
            Icons.delete_outline,
            size: 18,
            color: isClosed ? Colors.grey : Colors.red,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: isClosed ? 'Closed cycles cannot be deleted' : 'Delete',
        ),
        
        // Set Active button
        if (!isClosed && !cycle['is_active'])
          TextButton(
            onPressed: () => _setActiveCycle(cycle),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(0, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Set Active',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF10B981),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredCycles.length;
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

  // Modal — opened through showDialog (Dialog has no visible/onDismiss
  // parameters in Flutter; those were web-style props).
  void _showCycleDialog() {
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
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Cycle' : 'Create Cycle',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Name', true),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _nameController,
                      decoration: _buildInputDecoration('Enter cycle name'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Start and End Date
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Start Date', true),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _startDateController,
                            readOnly: true,
                            onTap: () => _selectDate(dialogContext, true),
                            decoration: _buildDateDecoration(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('End Date', true),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _endDateController,
                            readOnly: true,
                            onTap: () => _selectDate(dialogContext, false),
                            decoration: _buildDateDecoration(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Active checkbox
                Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: (value) {
                        setState(() {
                          _isActive = value ?? false;
                        });
                      },
                      activeColor: const Color(0xFF2563EB),
                    ),
                    const Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF0F172A),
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
                      decoration: _buildInputDecoration('Enter description (optional)'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Actions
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
                      onPressed: () => _saveCycle(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(_isEditing ? 'Update' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildDateDecoration() {
    return InputDecoration(
      hintText: 'Select date',
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF94A3B8),
      ),
      suffixIcon: const Icon(
        Icons.calendar_today,
        size: 18,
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

  Future<void> _selectDate(BuildContext dialogContext, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: dialogContext,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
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
        if (isStart) {
          _startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
        } else {
          _endDateController.text = DateFormat('yyyy-MM-dd').format(picked);
        }
      });
    }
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
}