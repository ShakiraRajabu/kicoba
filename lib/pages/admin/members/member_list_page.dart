// lib/pages/admin/members/member_list_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../widgets/admin/create_member_modal.dart';
import '../../../widgets/admin/delete_member_modal.dart';
import '../../../widgets/admin/edit_member_modal.dart';

/// Admin "List Members" page. Shows member stats, a searchable/paginated
/// members table and wires CRUD actions to the shared modal widgets found
/// in lib/widgets/admin/ (Create/Edit/Delete member modals).
class MembersPage extends StatefulWidget {
  /// Optional callback invoked when a member should be opened in the
  /// details (view) page. When null, the eye action falls back to the
  /// edit modal.
  final ValueChanged<Map<String, dynamic>>? onViewMember;

  const MembersPage({
    super.key,
    this.onViewMember,
  });

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  // Search controller
  final TextEditingController _searchController = TextEditingController();

  // Mock members data
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _filteredMembers = [];

  // Selected member for edit/delete modals
  Map<String, dynamic>? _selectedMember;

  // Stats
  int _totalMembers = 0;
  int _activeMembers = 0;
  int _inactiveMembers = 0;
  double _totalSavings = 0;

  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _searchController.addListener(_filterMembers);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterMembers);
    _searchController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    // Generate mock members
    _members = List.generate(25, (index) {
      final statuses = ['Active', 'Active', 'Active', 'Active', 'Inactive'];
      final names = [
        'John Doe', 'Jane Smith', 'Michael Brown', 'Sarah Wilson',
        'David Kim', 'Emily Davis', 'Robert Taylor', 'Lisa Anderson',
        'James Martin', 'Mary Johnson', 'William Moore', 'Patricia Lee',
        'Charles Clark', 'Barbara Wright', 'Thomas King', 'Nancy Green',
        'Joseph Adams', 'Betty Baker', 'Christopher Perez', 'Susan Hill',
        'Daniel Scott', 'Linda Nelson', 'Matthew Carter', 'Karen Mitchell',
        'Anthony Roberts'
      ];

      final name = names[index % names.length];
      final email = '${name.toLowerCase().replaceAll(' ', '.')}@example.com';

      return {
        'id': index + 1,
        'name': name,
        'email': email,
        'member_number':
            'MBR-2024-${(index + 1).toString().padLeft(3, '0')}',
        'phone': '+255 7${(index + 1).toString().padLeft(8, '0')}',
        'join_date': DateTime(2024, (index % 12) + 1, (index % 28) + 1),
        'total_shares_balance': (index + 1) * 500000.0,
        'total_savings_balance': (index + 1) * 1000000.0,
        'status': statuses[index % statuses.length],
        'address': '${index + 1} Main Street, Dar es Salaam',
      };
    });

    _updateStats();
    _filterMembers();
  }

  void _updateStats() {
    _totalMembers = _members.length;
    _activeMembers = _members.where((m) => m['status'] == 'Active').length;
    _inactiveMembers = _members.where((m) => m['status'] == 'Inactive').length;
    _totalSavings =
        _members.fold(0.0, (sum, m) => sum + (m['total_savings_balance'] as double));
  }

  void _filterMembers() {
    final query = _searchController.text.toLowerCase().trim();

    if (query.isEmpty) {
      _filteredMembers = List.from(_members);
    } else {
      _filteredMembers = _members.where((member) {
        return member['name'].toLowerCase().contains(query) ||
            member['email'].toLowerCase().contains(query) ||
            member['member_number'].toLowerCase().contains(query) ||
            member['phone'].contains(query);
      }).toList();
    }

    _totalPages = (_filteredMembers.length / _itemsPerPage).ceil();
    if (_currentPage > _totalPages) _currentPage = 1;
    setState(() {});
  }

  List<Map<String, dynamic>> _getPaginatedMembers() {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredMembers.sublist(
      start,
      end > _filteredMembers.length ? _filteredMembers.length : end,
    );
  }

  // ---------------------------------------------------------------------------
  // CRUD handlers wired to the shared modal widgets (lib/widgets/admin/)
  // ---------------------------------------------------------------------------

  void _openCreateMemberModal() {
    showDialog(
      context: context,
      builder: (context) => CreateMemberModal(
        onMemberCreated: _createMember,
      ),
    );
  }

  void _createMember(Map<String, dynamic> data) {
    final nextId = (_members.isEmpty
            ? 0
            : _members.map((m) => m['id'] as int).reduce((a, b) => a > b ? a : b)) +
        1;

    final newMember = {
      ...data,
      'id': nextId,
      'member_number': 'MBR-2024-${nextId.toString().padLeft(3, '0')}',
      'total_shares_balance': 0.0,
      'total_savings_balance': 0.0,
    };

    setState(() {
      _members.insert(0, newMember);
      _updateStats();
      _filterMembers();
    });
  }

  void _openEditMemberModal(Map<String, dynamic> member) {
    setState(() {
      _selectedMember = member;
    });

    showDialog(
      context: context,
      builder: (context) => EditMemberModal(
        member: member,
        onMemberUpdated: _updateMember,
      ),
    );
  }

  void _updateMember(Map<String, dynamic> updated) {
    final index =
        _members.indexWhere((m) => m['id'] == updated['id']);
    if (index == -1) return;

    setState(() {
      _members[index] = updated;
      _updateStats();
      _filterMembers();
    });
  }

  void _openDeleteMemberModal(Map<String, dynamic> member) {
    setState(() {
      _selectedMember = member;
    });

    showDialog(
      context: context,
      builder: (context) => DeleteMemberModal(
        member: member,
        onMemberDeleted: _deleteMember,
      ),
    );
  }

  void _deleteMember() {
    final selected = _selectedMember;
    if (selected == null) return;

    setState(() {
      _members.removeWhere((m) => m['id'] == selected['id']);
      _selectedMember = null;
      _updateStats();
      _filterMembers();
    });
  }

  void _openViewMember(Map<String, dynamic> member) {
    if (widget.onViewMember != null) {
      widget.onViewMember!(member);
    } else {
      _openEditMemberModal(member);
    }
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedMembers = _getPaginatedMembers();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Header
          _buildPageHeader(),
          const SizedBox(height: 16),

          // Stats Cards
          _buildStatsCards(),
          const SizedBox(height: 16),

          // Members Table
          _buildMembersTable(paginatedMembers),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    final Widget titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Members',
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
              ' / Members',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ],
    );

    final Widget addButton = ElevatedButton.icon(
      onPressed: _openCreateMemberModal,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Add New Member'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );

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
      // Stack the title above the button on narrow screens so nothing
      // overflows horizontally.
      child: LayoutBuilder(builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: addButton,
              ),
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: titleBlock),
            const SizedBox(width: 12),
            addButton,
          ],
        );
      }),
    );
  }

  Widget _buildStatsCards() {
    return LayoutBuilder(builder: (context, constraints) {
      final bool isNarrow = constraints.maxWidth < 720;

      final cards = [
        _buildStatCard(
          icon: Icons.people,
          title: 'Total Members',
          value: '$_totalMembers',
          subtitle: 'All',
          color: Colors.blue,
        ),
        _buildStatCard(
          icon: Icons.person,
          title: 'Active',
          value: '$_activeMembers',
          subtitle: 'Active',
          color: Colors.green,
        ),
        _buildStatCard(
          icon: Icons.attach_money,
          title: 'Total Savings',
          value: 'TSh ${_formatCurrency(_totalSavings)}',
          subtitle: 'TZS',
          color: Colors.orange,
        ),
        _buildStatCard(
          icon: Icons.person_off,
          title: 'Inactive',
          value: '$_inactiveMembers',
          subtitle: 'Inactive',
          color: Colors.red,
        ),
      ];

      if (!isNarrow) {
        return Row(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: cards[i]),
            ],
          ],
        );
      }

      // Mobile: 2x2 grid of stat cards.
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 12),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    });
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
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
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersTable(List<Map<String, dynamic>> members) {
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'All Members',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search name, email or number...',
                        hintStyle: const TextStyle(fontSize: 13),
                        prefixIcon: const Icon(Icons.search,
                            size: 20, color: Color(0xFF94A3B8)),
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
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Table — wide screens get the data table, narrow screens get a
          // card list so nothing ever overflows horizontally.
          if (members.isEmpty)
            _buildEmptyState()
          else
            LayoutBuilder(builder: (context, constraints) {
              final bool isNarrow = constraints.maxWidth < 720;
              if (isNarrow) {
                return _buildMobileMemberList(members);
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 900,
                child: Column(
                  children: [
                    // Table Header Row
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: const [
                          Expanded(
                              flex: 2,
                              child: Text('Member',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Member #',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Phone',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Join Date',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Shares',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Savings',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('Status',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                          Expanded(
                              flex: 1,
                              child: Text('',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12))),
                        ],
                      ),
                    ),

                    // Table Body
                    ...members.map((member) => InkWell(
                      onTap: () => _openViewMember(member),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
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
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFF2563EB),
                                    child: Text(
                                      member['name'][0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          member['name'],
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0F172A),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          member['email'],
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF94A3B8),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                member['member_number'],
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
                                member['phone'],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                DateFormat('yyyy-MM-dd')
                                    .format(member['join_date']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                _formatCurrency(member['total_shares_balance']),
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
                                _formatCurrency(
                                    member['total_savings_balance']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: _buildStatusBadge(member['status']),
                            ),
                            Expanded(
                              flex: 1,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: () => _openViewMember(member),
                                    icon: const Icon(Icons.visibility,
                                        size: 18, color: Color(0xFF94A3B8)),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'View',
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () =>
                                        _openEditMemberModal(member),
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 18, color: Color(0xFF94A3B8)),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'Edit',
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () =>
                                        _openDeleteMemberModal(member),
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: Colors.red),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            );
            }),

          // Pagination
          if (_filteredMembers.length > _itemsPerPage)
            Container(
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
                      'Showing ${((_currentPage - 1) * _itemsPerPage) + 1} to ${((_currentPage) * _itemsPerPage) > _filteredMembers.length ? _filteredMembers.length : ((_currentPage) * _itemsPerPage)} of ${_filteredMembers.length} entries',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _currentPage > 1
                            ? () {
                                setState(() {
                                  _currentPage--;
                                });
                              }
                            : null,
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
                        onPressed: _currentPage < _totalPages
                            ? () {
                                setState(() {
                                  _currentPage++;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Card-style member list shown on narrow screens instead of the wide
  /// data table — guarantees no horizontal overflow on phones.
  Widget _buildMobileMemberList(List<Map<String, dynamic>> members) {
    return Column(
      children: [
        for (final member in members)
          InkWell(
            onTap: () => _openViewMember(member),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFE2E8F0).withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: avatar + name/email + status badge
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFF2563EB),
                        child: Text(
                          member['name'][0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member['name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              member['email'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusBadge(member['status']),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Details line
                  Text(
                    '${member['member_number']}  •  ${member['phone']}  •  ${DateFormat('yyyy-MM-dd').format(member['join_date'])}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Bottom row: balances + actions
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Shares',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _formatCurrency(member['total_shares_balance']),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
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
                            const Text(
                              'Savings',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _formatCurrency(member['total_savings_balance']),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _openViewMember(member),
                        icon: const Icon(Icons.visibility,
                            size: 18, color: Color(0xFF94A3B8)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'View',
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () => _openEditMemberModal(member),
                        icon: const Icon(Icons.edit_outlined,
                            size: 18, color: Color(0xFF94A3B8)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Edit',
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () => _openDeleteMemberModal(member),
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: Colors.red),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Delete',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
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
              Icons.people_outline,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No members found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get started by registering your first member.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _openCreateMemberModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add First Member'),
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

  Widget _buildStatusBadge(String status) {
    final isActive = status == 'Active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 14,
            color: isActive ? Colors.green.shade700 : Colors.red.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}