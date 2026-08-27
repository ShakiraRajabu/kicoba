// lib/widgets/admin/admin_bottom_nav.dart
import 'package:flutter/material.dart';
import '../../models/nav_category.dart';

/// A modern, mobile-first bottom navigation bar for the admin area,
/// similar in spirit to apps like YouTube: the most important
/// sections are always visible at the bottom, while secondary
/// sections are tucked away inside a "More" menu.
class AdminBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const AdminBottomNav({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  static const Color _activeColor = Color(0xFF2563EB);
  static const Color _inactiveColor = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final bottomCategories = AdminNavData.bottomBarCategoryIndices
        .map((i) => AdminNavData.allCategories[i])
        .toList();

    // Determine which bottom item (if any) is active.
    int selected = -1;
    for (int i = 0; i < bottomCategories.length; i++) {
      if (bottomCategories[i].isActive(currentIndex)) {
        selected = i;
        break;
      }
    }
    final bool moreActive =
        selected == -1 && AdminNavData.isMoreActive(currentIndex);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: const Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (int i = 0; i < bottomCategories.length; i++)
                Expanded(
                  child: _NavBarItem(
                    icon: bottomCategories[i].icon,
                    label: bottomCategories[i].title,
                    isActive: selected == i,
                    activeColor: _activeColor,
                    inactiveColor: _inactiveColor,
                    onTap: () => _handleCategoryTap(context, bottomCategories[i]),
                  ),
                ),
              Expanded(
                child: _NavBarItem(
                  icon: Icons.more_horiz,
                  label: 'More',
                  isActive: moreActive,
                  activeColor: _activeColor,
                  inactiveColor: _inactiveColor,
                  onTap: () => _showMoreMenu(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleCategoryTap(BuildContext context, NavCategory category) {
    if (category.subItems.isEmpty) {
      onItemSelected(category.baseIndex);
      return;
    }
    _showSubItemsSheet(context, category);
  }

  void _showSubItemsSheet(BuildContext context, NavCategory category) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _NavSheet(
          categories: [category],
          currentIndex: currentIndex,
          onItemSelected: (index) {
            Navigator.pop(context);
            onItemSelected(index);
          },
        );
      },
    );
  }

  void _showMoreMenu(BuildContext context) {
    final moreCategories = AdminNavData.moreMenuCategoryIndices
        .map((i) => AdminNavData.allCategories[i])
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _NavSheet(
          title: 'More',
          categories: moreCategories,
          currentIndex: currentIndex,
          onItemSelected: (index) {
            Navigator.pop(context);
            onItemSelected(index);
          },
        );
      },
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : inactiveColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bottom sheet that lists one or more [NavCategory] items. Categories
/// with sub-items are rendered as expandable sections; categories
/// without sub-items are rendered as simple, directly-tappable rows.
class _NavSheet extends StatefulWidget {
  final String? title;
  final List<NavCategory> categories;
  final int currentIndex;
  final Function(int) onItemSelected;

  const _NavSheet({
    this.title,
    required this.categories,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  State<_NavSheet> createState() => _NavSheetState();
}

class _NavSheetState extends State<_NavSheet> {
  final Map<int, bool> _expanded = {};

  @override
  void initState() {
    super.initState();
    // Auto-expand the category that already contains the current index.
    for (int i = 0; i < widget.categories.length; i++) {
      _expanded[i] = widget.categories[i].isActive(widget.currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (widget.title != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    widget.title!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (int i = 0; i < widget.categories.length; i++)
                    _buildCategory(i, widget.categories[i]),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildCategory(int index, NavCategory category) {
    final bool isActive = category.isActive(widget.currentIndex);

    if (category.subItems.isEmpty) {
      return ListTile(
        leading: Icon(
          category.icon,
          color: isActive ? const Color(0xFF2563EB) : const Color(0xFF64748B),
        ),
        title: Text(
          category.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
          ),
        ),
        onTap: () => widget.onItemSelected(category.baseIndex),
      );
    }

    final bool expanded = _expanded[index] ?? false;
    final int currentSubIndex = widget.currentIndex - category.baseIndex;

    return Column(
      children: [
        ListTile(
          leading: Icon(
            category.icon,
            color: isActive ? const Color(0xFF2563EB) : const Color(0xFF64748B),
          ),
          title: Text(
            category.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
            ),
          ),
          trailing: Icon(
            expanded ? Icons.expand_less : Icons.expand_more,
            color: const Color(0xFF94A3B8),
          ),
          onTap: () {
            setState(() {
              _expanded[index] = !expanded;
            });
          },
        ),
        if (expanded)
          ...category.subItems.asMap().entries.map((entry) {
            final subIndex = entry.key;
            final subItem = entry.value;
            final bool isSubActive = currentSubIndex == subIndex;
            return Padding(
              padding: const EdgeInsets.only(left: 32),
              child: ListTile(
                dense: true,
                leading: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isSubActive
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF94A3B8),
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(
                  subItem,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSubActive ? FontWeight.w700 : FontWeight.w400,
                    color: isSubActive
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF475569),
                  ),
                ),
                onTap: () =>
                    widget.onItemSelected(category.baseIndex + subIndex),
              ),
            );
          }),
      ],
    );
  }
}
