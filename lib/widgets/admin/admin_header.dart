// lib/widgets/admin_header.dart
import 'package:flutter/material.dart';
import '../../models/user_model.dart';

class AdminHeader extends StatefulWidget {
  final String pageTitle;
  final UserModel user;
  final VoidCallback onMenuPressed;
  final VoidCallback onLogout;

  const AdminHeader({
    super.key,
    required this.pageTitle,
    required this.user,
    required this.onMenuPressed,
    required this.onLogout,
  });

  @override
  State<AdminHeader> createState() => _AdminHeaderState();
}

class _AdminHeaderState extends State<AdminHeader> {
  bool _isDarkMode = false;
  bool _isFullscreen = false;

  // Mock notifications
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'New member registered',
      'message': 'John Doe has joined VICOBA Group A',
      'time': '2 minutes ago',
      'read': false,
    },
    {
      'title': 'Loan application submitted',
      'message': 'Jane Smith applied for a loan of \$5,000',
      'time': '36 minutes ago',
      'read': false,
    },
    {
      'title': 'Contribution reminder',
      'message': 'Group B members need to submit contributions by Friday',
      'time': '53 minutes ago',
      'read': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Left side: Menu toggle and page title
          Flexible(
            flex: 1,
            child: Row(
              children: [
                // Mobile menu button
                IconButton(
                  onPressed: widget.onMenuPressed,
                  icon: const Icon(
                    Icons.menu,
                    color: Color(0xFF1E293B),
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  iconSize: 24,
                ),
                const SizedBox(width: 16),
                // Page title
                Flexible(
                  child: Text(
                    widget.pageTitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          
          // Right side: Actions
          Flexible(
            flex: 2,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                children: [
                  // Search
                  _buildHeaderIcon(
                    icon: Icons.search_outlined,
                    onTap: () {
                      _showSearchDialog(context);
                    },
                  ),
                  const SizedBox(width: 8),
                  
                  // Language (simplified)
                  _buildHeaderIcon(
                    icon: Icons.language_outlined,
                    onTap: () {
                      // Show language options
                    },
                  ),
                  const SizedBox(width: 8),
                  
                  // Fullscreen
                  _buildHeaderIcon(
                    icon: _isFullscreen 
                        ? Icons.fullscreen_exit_outlined 
                        : Icons.fullscreen_outlined,
                    onTap: () {
                      setState(() {
                        _isFullscreen = !_isFullscreen;
                      });
                      // TODO: Implement fullscreen
                    },
                  ),
                  const SizedBox(width: 8),
                  
                  // Dark/Light mode
                  _buildHeaderIcon(
                    icon: _isDarkMode 
                        ? Icons.light_mode_outlined 
                        : Icons.dark_mode_outlined,
                    onTap: () {
                      setState(() {
                        _isDarkMode = !_isDarkMode;
                      });
                      // TODO: Implement theme toggle
                    },
                  ),
                  const SizedBox(width: 8),
                  
                  // Notifications
                  _buildNotificationDropdown(),
                  const SizedBox(width: 8),
                  
                  // User profile
                  _buildUserProfileDropdown(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        icon,
        color: const Color(0xFF64748B),
        size: 20,
      ),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(),
      splashRadius: 20,
    );
  }

  Widget _buildNotificationDropdown() {
    int unreadCount = _notifications.where((n) => !n['read']).length;
    
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'mark_all_read') {
          setState(() {
            for (var notification in _notifications) {
              notification['read'] = true;
            }
          });
        }
      },
      offset: const Offset(0, 40),
      child: Stack(
        children: [
          const Icon(
            Icons.notifications_outlined,
            color: Color(0xFF64748B),
            size: 20,
          ),
          if (unreadCount > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      itemBuilder: (context) => [
        const PopupMenuItem<String>(
          value: 'header',
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4),
            ],
          ),
        ),
        const PopupMenuDivider(),
        ..._notifications.map((notification) => PopupMenuItem<String>(
              value: notification['title'],
              enabled: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4, right: 12),
                    decoration: BoxDecoration(
                      color: notification['read'] 
                          ? const Color(0xFFE2E8F0)
                          : const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['title'],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: notification['read'] 
                                ? FontWeight.w500 
                                : FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          notification['message'],
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          notification['time'],
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'mark_all_read',
          child: Center(
            child: Text(
              'Mark all as read',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2563EB),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserProfileDropdown() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'logout') {
          widget.onLogout();
        } else if (value == 'profile') {
          // TODO: Navigate to profile page
        }
      },
      offset: const Offset(0, 40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFEFF6FF),
              child: Text(
                widget.user.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_drop_down,
              color: Color(0xFF64748B),
              size: 20,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'header',
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.user.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.user.email,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: widget.user.status == 'Active'
                          ? const Color(0xFF10B981).withValues(alpha: 0.1)
                          : const Color(0xFFEF4444).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.user.status == 'Active'
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          color: widget.user.status == 'Active'
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.user.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: widget.user.status == 'Active'
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.user.role,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(
                Icons.person_outline,
                color: Color(0xFF64748B),
                size: 18,
              ),
              SizedBox(width: 12),
              Text('Profile Details'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(
                Icons.logout_outlined,
                color: Color(0xFFEF4444),
                size: 18,
              ),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Search'),
        content: TextField(
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onSubmitted: (value) {
            // TODO: Implement search
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}