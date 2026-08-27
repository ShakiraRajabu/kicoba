// lib/widgets/admin_sidebar.dart
import 'package:flutter/material.dart';
import '../geometric_logo.dart';

class AdminSidebar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const AdminSidebar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  bool _isExpanded = true;
  final Map<int, bool> _expandedMenus = {};

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _menuItems.length; i++) {
      _expandedMenus[i] = false;
    }
  }

  void _toggleMenu(int index) {
    setState(() {
      _expandedMenus[index] = !(_expandedMenus[index] ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _isExpanded ? 280 : 72,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Logo Section
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: _isExpanded
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 32,
                        height: 32,
                        child: GeometricLogo(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'VICOBA',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2563EB),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  )
                : const Center(
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: GeometricLogo(),
                    ),
                  ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Navigation Items
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  if (_isExpanded)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'NAVIGATION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  _buildNavItem(
                    index: 0,
                    icon: Icons.airplay,
                    title: 'Dashboards',
                    hasSubmenu: false,
                    isActive: widget.currentIndex == 0,
                    onTap: () {
                      widget.onItemSelected(0);
                    },
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 1,
                    icon: Icons.cast,
                    title: 'User Management',
                    subItems: ['Users', 'Roles', 'Permissions'],
                    isActive:
                        widget.currentIndex >= 1 && widget.currentIndex <= 3,
                    onTap: () => _toggleMenu(1),
                    isExpanded: _expandedMenus[1] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(1 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 1,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 2,
                    icon: Icons.person_add,
                    title: 'Members',
                    subItems: [
                      'List Members',
                      'Attendance',
                      'Dividends',
                      'Cycles',
                    ],
                    isActive:
                        widget.currentIndex >= 4 && widget.currentIndex <= 7,
                    onTap: () => _toggleMenu(2),
                    isExpanded: _expandedMenus[2] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(4 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 4,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 3,
                    icon: Icons.attach_money,
                    title: 'Loan Management',
                    subItems: [
                      'Loan Products',
                      'All Loans',
                      'Loan Applications',
                      'Loan Repayments',
                    ],
                    isActive:
                        widget.currentIndex >= 8 && widget.currentIndex <= 11,
                    onTap: () => _toggleMenu(3),
                    isExpanded: _expandedMenus[3] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(8 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 8,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 4,
                    icon: Icons.attach_money,
                    title: 'Contributions',
                    subItems: ['List Contributions', 'Contribution Types'],
                    isActive:
                        widget.currentIndex >= 12 && widget.currentIndex <= 13,
                    onTap: () => _toggleMenu(4),
                    isExpanded: _expandedMenus[4] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(12 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 12,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 5,
                    icon: Icons.file_present,
                    title: 'Expenses',
                    subItems: ['List Expenses', 'Expense Categories'],
                    isActive:
                        widget.currentIndex >= 14 && widget.currentIndex <= 15,
                    onTap: () => _toggleMenu(5),
                    isExpanded: _expandedMenus[5] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(14 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 14,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 6,
                    icon: Icons.account_balance,
                    title: 'Accounting',
                    subItems: [
                      'Chart of Accounts',
                      'Member Account Transactions',
                      'Journal',
                      'Ledger',
                      'Trial Balance',
                      'Balance Sheet',
                      'Cash Flow',
                    ],
                    isActive:
                        widget.currentIndex >= 16 && widget.currentIndex <= 22,
                    onTap: () => _toggleMenu(6),
                    isExpanded: _expandedMenus[6] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(16 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 16,
                  ),
                  const SizedBox(height: 4),
                  _buildNavItemWithSubmenu(
                    index: 7,
                    icon: Icons.settings,
                    title: 'Settings',
                    subItems: [
                      'General Settings',
                      'Dividend Rules',
                      'Audit Logs',
                    ],
                    isActive:
                        widget.currentIndex >= 23 && widget.currentIndex <= 25,
                    onTap: () => _toggleMenu(7),
                    isExpanded: _expandedMenus[7] ?? false,
                    onSubItemTap: (subIndex) {
                      widget.onItemSelected(23 + subIndex);
                    },
                    currentSubIndex: widget.currentIndex - 23,
                  ),
                ],
              ),
            ),
          ),
          // Toggle Button at bottom
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: IconButton(
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              icon: Icon(
                _isExpanded ? Icons.chevron_left : Icons.chevron_right,
                color: const Color(0xFF64748B),
                size: 20,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String title,
    required bool hasSubmenu,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF2563EB).withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF64748B),
                ),
                if (_isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w500,
                        color: isActive
                            ? const Color(0xFF2563EB)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                  if (hasSubmenu)
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: const Color(0xFF94A3B8),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItemWithSubmenu({
    required int index,
    required IconData icon,
    required String title,
    required List<String> subItems,
    required bool isActive,
    required VoidCallback onTap,
    required bool isExpanded,
    required Function(int) onSubItemTap,
    required int currentSubIndex,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF2563EB).withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: isActive
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF64748B),
                    ),
                    if (_isExpanded) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: const Color(0xFF94A3B8),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_isExpanded && isExpanded)
          Container(
            margin: const EdgeInsets.only(left: 20),
            child: Column(
              children: subItems.asMap().entries.map((entry) {
                final subIndex = entry.key;
                final subItem = entry.value;
                final isSubActive = currentSubIndex == subIndex;

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onSubItemTap(subIndex),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSubActive
                              ? const Color(0xFF2563EB).withValues(alpha: 0.08)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: isSubActive
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF94A3B8),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                subItem,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSubActive
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: isSubActive
                                      ? const Color(0xFF2563EB)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboards', 'subItems': []},
    {
      'title': 'User Management',
      'subItems': ['Users', 'Roles', 'Permissions']
    },
    {
      'title': 'Members',
      'subItems': ['List Members', 'Attendance', 'Dividends', 'Cycles']
    },
    {
      'title': 'Loan Management',
      'subItems': [
        'Loan Products',
        'All Loans',
        'Loan Applications',
        'Loan Repayments'
      ]
    },
    {
      'title': 'Contributions',
      'subItems': ['List Contributions', 'Contribution Types']
    },
    {
      'title': 'Expenses',
      'subItems': ['List Expenses', 'Expense Categories']
    },
    {
      'title': 'Accounting',
      'subItems': [
        'Chart of Accounts',
        'Member Account Transactions',
        'Journal',
        'Ledger',
        'Trial Balance',
        'Balance Sheet',
        'Cash Flow'
      ]
    },
    {
      'title': 'Settings',
      'subItems': ['General Settings', 'Dividend Rules', 'Audit Logs']
    },
  ];
}