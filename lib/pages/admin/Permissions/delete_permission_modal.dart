// lib/widgets/permissions/delete_permission_modal.dart
import 'package:flutter/material.dart';

class DeletePermissionModal extends StatefulWidget {
  final Map<String, dynamic> permission;
  final VoidCallback onPermissionDeleted;

  const DeletePermissionModal({
    super.key,
    required this.permission,
    required this.onPermissionDeleted,
  });

  @override
  State<DeletePermissionModal> createState() => _DeletePermissionModalState();
}

class _DeletePermissionModalState extends State<DeletePermissionModal> {
  bool _isLoading = false;

  void _deletePermission() {
    // Check if permission has roles assigned
    if ((widget.permission['roles_count'] ?? 0) > 0) {
      _showSnackBar('Cannot delete permission assigned to roles', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
      });
      
      // Close modal and notify parent
      if (!mounted) return;
      Navigator.pop(context);
      widget.onPermissionDeleted();
      
      _showSnackBar('Permission deleted successfully', Colors.green);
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

  @override
  Widget build(BuildContext context) {
    final hasRoles = (widget.permission['roles_count'] ?? 0) > 0;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(0),
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Danger Color
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Delete Permission',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _isLoading ? null : () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            
            // Body
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: hasRoles 
                          ? Colors.orange.withValues(alpha: 0.1) 
                          : Colors.red.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.key_off,
                      size: 48,
                      color: hasRoles ? Colors.orange : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Title
                  Text(
                    hasRoles
                        ? 'Cannot Delete Permission'
                        : 'Are you sure you want to delete this permission?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    hasRoles
                        ? 'This permission is assigned to ${widget.permission['roles_count']} roles. You must remove it from all roles before deleting.'
                        : 'This action cannot be undone. All roles with this permission will lose it.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: hasRoles ? Colors.orange : const Color(0xFF64748B),
                    ),
                  ),
                  
                  if (!hasRoles) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: const Text(
                              'Warning: Permissions assigned to roles cannot be deleted. Remove them from roles first.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFF59E0B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  if (!hasRoles) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _deletePermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.delete_outline, size: 18),
                                SizedBox(width: 8),
                                Text('Yes, Delete Permission'),
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
