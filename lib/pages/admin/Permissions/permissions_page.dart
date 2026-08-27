// lib/pages/admin/permissions_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_permission_modal.dart';
import 'delete_permission_modal.dart';
import 'edit_permission_modal.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  // Search controller
  final TextEditingController _searchController = TextEditingController();
  
  // Mock permissions data
  List<Map<String, dynamic>> _permissions = [];
  List<Map<String, dynamic>> _filteredPermissions = [];
  
  // Selected permission for modals
  
  // Stats
  int _totalPermissions = 0;
  int _webGuardCount = 0;
  int _apiGuardCount = 0;
  int _categoryCount = 0;
  
  // Form controllers for create/edit
  final TextEditingController _nameController = TextEditingController();

  // Permission categories
  final Map<String, List<String>> _permissionCategories = {
    'Dashboard': ['view_dashboard'],
    'Members': ['view_members', 'create_members', 'edit_members', 'delete_members'],
    'Loans': ['view_loans', 'create_loans', 'edit_loans', 'delete_loans'],
    'Contributions': ['view_contributions', 'create_contributions', 'edit_contributions', 'delete_contributions'],
    'Users': ['view_users', 'create_users', 'edit_users', 'delete_users'],
    'Roles': ['view_roles', 'create_roles', 'edit_roles', 'delete_roles'],
    'Settings': ['manage_settings'],
    'Reports': ['view_reports', 'export_reports'],
  };
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterPermissions);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterPermissions);
    _searchController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Generate mock permissions
    final allPermissions = <Map<String, dynamic>>[];
    int id = 1;
    
    for (var entry in _permissionCategories.entries) {
      for (var perm in entry.value) {
        final guard = id % 3 == 0 ? 'api' : 'web';
        final roles = guard == 'web' 
            ? ['1', '2', '3'] 
            : ['1', '2'];
        
        allPermissions.add({
          'id': id.toString(),
          'name': perm,
          'guard_name': guard,
          'category': entry.key,
          'roles': roles,
          'roles_count': roles.length,
          'created_at': DateTime(2024, (id % 12) + 1, (id % 28) + 1),
        });
        id++;
      }
    }
    
    _permissions = allPermissions;
    _categoryCount = _permissionCategories.length;
    _updateStats();
    _filterPermissions();
  }

  void _updateStats() {
    _totalPermissions = _permissions.length;
    _webGuardCount = _permissions.where((p) => p['guard_name'] == 'web').length;
    _apiGuardCount = _permissions.where((p) => p['guard_name'] == 'api').length;
  }

  void _filterPermissions() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      _filteredPermissions = List.from(_permissions);
    } else {
      _filteredPermissions = _permissions.where((perm) {
        return perm['name'].toLowerCase().contains(query) ||
               perm['guard_name'].toLowerCase().contains(query) ||
               perm['category'].toLowerCase().contains(query);
      }).toList();
    }
    
    _totalPages = (_filteredPermissions.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedPermissions() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredPermissions.sublist(
      start,
      end > _filteredPermissions.length ? _filteredPermissions.length : end,
    );
  }

  void _showCreatePermissionModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => CreatePermissionModal(
        onPermissionCreated: () {
          _showSnackBar('Permission created successfully', Colors.green);
        },
      ),
    );
  }

  void _showEditPermissionModal(Map<String, dynamic> permission) {
    showDialog(
      context: context,
      builder: (dialogContext) => EditPermissionModal(
        permission: permission,
        onPermissionUpdated: () {
          _showSnackBar('Permission updated successfully', Colors.green);
        },
      ),
    );
  }

  void _showDeletePermissionModal(Map<String, dynamic> permission) {
    showDialog(
      context: context,
      builder: (dialogContext) => DeletePermissionModal(
        permission: permission,
        onPermissionDeleted: () {
          setState(() {
            _permissions.removeWhere((p) => p['id'] == permission['id']);
            _updateStats();
            _filterPermissions();
          });
          _showSnackBar('Permission deleted successfully', Colors.green);
        },
      ),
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

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedPermissions = _getPaginatedPermissions();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 16),

          // Stats Cards
          _buildStatsCards(),
          const SizedBox(height: 16),

          // Permissions Table
          _buildPermissionsTable(paginatedPermissions),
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
                    'Permission Management',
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
                        ' / Permissions',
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
          Row(
            children: [
              IconButton(
                onPressed: () {
                  // Toggle stats collapse
                },
                icon: const Icon(Icons.bar_chart, color: Color(0xFF2563EB)),
                tooltip: 'Toggle Stats',
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _showCreatePermissionModal,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add New Permission'),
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
              icon: Icons.key,
              title: 'Total Permissions',
              value: '$_totalPermissions',
              subtitle: 'All',
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.shield,
              title: 'Web Guard',
              value: '$_webGuardCount',
              subtitle: 'Web',
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.code,
              title: 'API Guard',
              value: '$_apiGuardCount',
              subtitle: 'API',
              color: Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.folder,
              title: 'Categories',
              value: '$_categoryCount',
              subtitle: 'Groups',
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
      child: FittedBox(
        fit: BoxFit.scaleDown,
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
      ),
    );
  }

  Widget _buildPermissionsTable(List<Map<String, dynamic>> permissions) {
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
              runSpacing: 8,
              children: [
                const Text(
                  'All Permissions',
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
                      hintText: 'Search by name or guard...',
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
          if (permissions.isEmpty)
            _buildEmptyState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 750,
                child: Column(
                  children: [
                    // Table Header Row
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: const [
                          Expanded(flex: 2, child: Text('Permission Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Guard', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Assigned Roles', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Created Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...permissions.map((permission) => Container(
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
                                    Icons.key,
                                    size: 16,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        permission['name'],
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0F172A),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (permission['category'] != null)
                                        Text(
                                          permission['category'],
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
                            child: _buildGuardBadge(permission['guard_name']),
                          ),
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.people,
                                      size: 12,
                                      color: Color(0xFF2563EB),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${permission['roles_count']} roles',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              _formatDate(permission['created_at']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => _showEditPermissionModal(permission),
                                  icon: const Icon(Icons.edit, size: 18, color: Color(0xFF2563EB)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Edit',
                                ),
                                const SizedBox(width: 8),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditPermissionModal(permission);
                                    } else if (value == 'delete') {
                                      _showDeletePermissionModal(permission);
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
          if (_filteredPermissions.length > _itemsPerPage)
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
              Icons.key_off,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No permissions found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get started by creating your first permission.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _showCreatePermissionModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add First Permission'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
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

  Widget _buildGuardBadge(String guard) {
    final isWeb = guard == 'web';
    final color = isWeb ? Colors.green : Colors.purple;
    final icon = isWeb ? Icons.shield : Icons.code;
    final label = isWeb ? 'Web' : 'API';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    final totalItems = _filteredPermissions.length;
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
        spacing: 12,
        runSpacing: 12,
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
