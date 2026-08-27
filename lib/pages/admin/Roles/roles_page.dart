// lib/pages/admin/roles_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_role_modal.dart';
import 'delete_role_modal.dart';
import 'edit_role_modal.dart';

class RolesPage extends StatefulWidget {
  const RolesPage({super.key});

  @override
  State<RolesPage> createState() => _RolesPageState();
}

class _RolesPageState extends State<RolesPage> {
  // Search controller
  final TextEditingController _searchController = TextEditingController();
  
  // Mock roles data
  List<Map<String, dynamic>> _roles = [];
  List<Map<String, dynamic>> _filteredRoles = [];
  
  // Selected role for modals
  
  // Stats
  int _totalRoles = 0;
  int _totalPermissions = 0;
  int _adminRoles = 0;
  int _customRoles = 0;
  
  // Form controllers for create/edit
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  // Available permissions (mock)
  final List<Map<String, dynamic>> _availablePermissions = [
    {'id': '1', 'name': 'view_dashboard', 'display_name': 'View Dashboard'},
    {'id': '2', 'name': 'view_members', 'display_name': 'View Members'},
    {'id': '3', 'name': 'create_members', 'display_name': 'Create Members'},
    {'id': '4', 'name': 'edit_members', 'display_name': 'Edit Members'},
    {'id': '5', 'name': 'delete_members', 'display_name': 'Delete Members'},
    {'id': '6', 'name': 'view_loans', 'display_name': 'View Loans'},
    {'id': '7', 'name': 'create_loans', 'display_name': 'Create Loans'},
    {'id': '8', 'name': 'edit_loans', 'display_name': 'Edit Loans'},
    {'id': '9', 'name': 'delete_loans', 'display_name': 'Delete Loans'},
    {'id': '10', 'name': 'view_contributions', 'display_name': 'View Contributions'},
    {'id': '11', 'name': 'create_contributions', 'display_name': 'Create Contributions'},
    {'id': '12', 'name': 'manage_users', 'display_name': 'Manage Users'},
    {'id': '13', 'name': 'manage_roles', 'display_name': 'Manage Roles'},
    {'id': '14', 'name': 'manage_settings', 'display_name': 'Manage Settings'},
    {'id': '15', 'name': 'view_reports', 'display_name': 'View Reports'},
  ];
  
  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterRoles);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterRoles);
    _searchController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Mock roles with permissions
    _roles = [
      {
        'id': '1',
        'name': 'Admin',
        'description': 'Full system access with all permissions',
        'permissions': _availablePermissions.map((p) => p['id']).toList(),
        'permissions_count': _availablePermissions.length,
        'users_count': 3,
        'created_at': DateTime(2024, 1, 15),
      },
      {
        'id': '2',
        'name': 'Manager',
        'description': 'Can manage members, loans, and contributions',
        'permissions': ['1', '2', '3', '4', '6', '7', '8', '10', '11', '15'],
        'permissions_count': 10,
        'users_count': 5,
        'created_at': DateTime(2024, 2, 1),
      },
      {
        'id': '3',
        'name': 'Member',
        'description': 'Basic access for VICOBA members',
        'permissions': ['1', '2', '6', '10', '15'],
        'permissions_count': 5,
        'users_count': 45,
        'created_at': DateTime(2024, 3, 1),
      },
      {
        'id': '4',
        'name': 'Accountant',
        'description': 'Full access to financial and accounting modules',
        'permissions': ['1', '2', '6', '7', '8', '9', '10', '11', '12', '15'],
        'permissions_count': 10,
        'users_count': 2,
        'created_at': DateTime(2024, 4, 1),
      },
      {
        'id': '5',
        'name': 'Viewer',
        'description': 'Read-only access to all modules',
        'permissions': ['1', '2', '6', '10', '15'],
        'permissions_count': 5,
        'users_count': 8,
        'created_at': DateTime(2024, 5, 1),
      },
    ];
    
    _totalPermissions = _availablePermissions.length;
    _adminRoles = _roles.where((r) => r['name'].contains('Admin')).length;
    _customRoles = _roles.length - _adminRoles;
    
    _updateStats();
    _filterRoles();
  }

  void _updateStats() {
    _totalRoles = _roles.length;
  }

  void _filterRoles() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      _filteredRoles = List.from(_roles);
    } else {
      _filteredRoles = _roles.where((role) {
        return role['name'].toLowerCase().contains(query) ||
               (role['description']?.toLowerCase() ?? '').contains(query);
      }).toList();
    }
    
    _totalPages = (_filteredRoles.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedRoles() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredRoles.sublist(
      start,
      end > _filteredRoles.length ? _filteredRoles.length : end,
    );
  }

  void _showCreateRoleModal() {
    showDialog(
      context: context,
      builder: (dialogContext) => CreateRoleModal(
        onRoleCreated: () {
          _showSnackBar('Role created successfully', Colors.green);
        },
      ),
    );
  }

  void _showEditRoleModal(Map<String, dynamic> role) {
    showDialog(
      context: context,
      builder: (dialogContext) => EditRoleModal(
        role: role,
        onRoleUpdated: () {
          _showSnackBar('Role updated successfully', Colors.green);
        },
      ),
    );
  }

  void _showDeleteRoleModal(Map<String, dynamic> role) {
    showDialog(
      context: context,
      builder: (dialogContext) => DeleteRoleModal(
        role: role,
        onRoleDeleted: () {
          setState(() {
            _roles.removeWhere((r) => r['id'] == role['id']);
            _updateStats();
            _filterRoles();
          });
          _showSnackBar('Role deleted successfully', Colors.green);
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
    final paginatedRoles = _getPaginatedRoles();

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

          // Roles Table
          _buildRolesTable(paginatedRoles),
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
                    'Role Management',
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
                        ' / Roles',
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
                onPressed: _showCreateRoleModal,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add New Role'),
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
              icon: Icons.shield,
              title: 'Total Roles',
              value: '$_totalRoles',
              subtitle: 'All',
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.key,
              title: 'Permissions',
              value: '$_totalPermissions',
              subtitle: 'Active',
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.admin_panel_settings,
              title: 'Admin Roles',
              value: '$_adminRoles',
              subtitle: 'Admin',
              color: Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.people,
              title: 'Custom Roles',
              value: '$_customRoles',
              subtitle: 'Custom',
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

  Widget _buildRolesTable(List<Map<String, dynamic>> roles) {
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
                  'All Roles',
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
          if (roles.isEmpty)
            _buildEmptyState()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 850,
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
                          Expanded(flex: 2, child: Text('Role Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 2, child: Text('Description', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Permissions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Users', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Created Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                          Expanded(flex: 1, child: Text('', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        ],
                      ),
                    ),
                    
                    // Table Body
                    ...roles.map((role) => Container(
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
                                    Icons.shield,
                                    size: 16,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    role['name'],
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
                            flex: 2,
                            child: Text(
                              role['description'] ?? 'No description',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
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
                                child: Text(
                                  '${role['permissions_count']} permissions',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2563EB),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.people,
                                      size: 12,
                                      color: Color(0xFF10B981),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${role['users_count'] ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF10B981),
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
                              _formatDate(role['created_at']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      onPressed: () => _showEditRoleModal(role),
                                      icon: const Icon(Icons.edit, size: 18, color: Color(0xFF2563EB)),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      tooltip: 'Edit',
                                    ),
                                    const SizedBox(width: 8),
                                    PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditRoleModal(role);
                                    } else if (value == 'delete') {
                                      _showDeleteRoleModal(role);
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
          if (_filteredRoles.length > _itemsPerPage)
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
              Icons.shield_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No roles found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get started by creating your first role.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _showCreateRoleModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add First Role'),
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

  Widget _buildPagination() {
    final totalItems = _filteredRoles.length;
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
