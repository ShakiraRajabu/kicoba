// lib/models/nav_category.dart
import 'package:flutter/material.dart';

/// Represents a navigation category used across the admin bottom
/// navigation bar and the "More" menu. Categories with [subItems]
/// expand into a list of selectable sub-sections, while categories
/// with an empty [subItems] list map directly to a single index.
class NavCategory {
  final IconData icon;
  final String title;
  final int baseIndex;
  final List<String> subItems;

  const NavCategory({
    required this.icon,
    required this.title,
    required this.baseIndex,
    this.subItems = const [],
  });

  /// The total number of selectable indices this category occupies.
  int get span => subItems.isEmpty ? 1 : subItems.length;

  /// Whether the provided [currentIndex] falls within this category.
  bool isActive(int currentIndex) {
    return currentIndex >= baseIndex && currentIndex < baseIndex + span;
  }
}

/// The single source of truth for the admin navigation structure.
/// This mirrors the original sidebar structure so that index-based
/// selection remains fully compatible across the app.
class AdminNavData {
  static const List<NavCategory> allCategories = [
    NavCategory(
      icon: Icons.dashboard_outlined,
      title: 'Dashboards',
      baseIndex: 0,
    ),
    NavCategory(
      icon: Icons.admin_panel_settings_outlined,
      title: 'User Management',
      baseIndex: 1,
      subItems: ['Users', 'Roles', 'Permissions'],
    ),
    NavCategory(
      icon: Icons.people_outline,
      title: 'Members',
      baseIndex: 4,
      subItems: ['List Members', 'Attendance', 'Dividends', 'Cycles'],
    ),
    NavCategory(
      icon: Icons.attach_money,
      title: 'Loan Management',
      baseIndex: 8,
      subItems: [
        'Loan Products',
        'All Loans',
        'Loan Applications',
        'Loan Repayments',
      ],
    ),
    NavCategory(
      icon: Icons.payments_outlined,
      title: 'Contributions',
      baseIndex: 12,
      subItems: ['List Contributions', 'Contribution Types'],
    ),
    NavCategory(
      icon: Icons.file_present_outlined,
      title: 'Expenses',
      baseIndex: 14,
      subItems: ['List Expenses', 'Expense Categories'],
    ),
    NavCategory(
      icon: Icons.account_balance_outlined,
      title: 'Accounting',
      baseIndex: 16,
      subItems: [
        'Chart of Accounts',
        'Member Account Transactions',
        'Journal',
        'Ledger',
        'Trial Balance',
        'Balance Sheet',
        'Cash Flow',
      ],
    ),
    NavCategory(
      icon: Icons.settings_outlined,
      title: 'Settings',
      baseIndex: 23,
      subItems: ['General Settings', 'Dividend Rules', 'Audit Logs'],
    ),
  ];

  /// Indices (into [allCategories]) shown directly on the bottom bar.
  static const List<int> bottomBarCategoryIndices = [0, 2, 3, 4];

  /// Indices (into [allCategories]) tucked away inside the "More" menu.
  static const List<int> moreMenuCategoryIndices = [1, 5, 6, 7];

  static bool isMoreActive(int currentIndex) {
    for (final i in moreMenuCategoryIndices) {
      if (allCategories[i].isActive(currentIndex)) return true;
    }
    return false;
  }
}
