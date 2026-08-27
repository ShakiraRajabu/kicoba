// lib/widgets/roles/edit_role_modal.dart
import 'package:flutter/material.dart';

class EditRoleModal extends StatefulWidget {
  final Map<String, dynamic> role;
  final VoidCallback onRoleUpdated;

  const EditRoleModal({
    super.key,
    required this.role,
    required this.onRoleUpdated,
  });

  @override
  State<EditRoleModal> createState() => _EditRoleModalState();
}

class _EditRoleModalState extends State<EditRoleModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<String> _selectedPermissions = [];
  bool _isLoading = false;

  // Mock permissions grouped by category
  final Map<String, List<Map<String, String>>> _permissionCategories = {
    'Dashboard': [
      {'id': '1', 'name': 'view_dashboard'},
    ],
    'Members': [
      {'id': '2', 'name': 'view_members'},
      {'id': '3', 'name': 'create_members'},
      {'id': '4', 'name': 'edit_members'},
      {'id': '5', 'name': 'delete_members'},
    ],
    'Loans': [
      {'id': '6', 'name': 'view_loans'},
      {'id': '7', 'name': 'create_loans'},
      {'id': '8', 'name': 'edit_loans'},
      {'id': '9', 'name': 'delete_loans'},
    ],
    'Contributions': [
      {'id': '10', 'name': 'view_contributions'},
      {'id': '11', 'name': 'create_contributions'},
      {'id': '12', 'name': 'edit_contributions'},
    ],
    'Users': [
      {'id': '13', 'name': 'view_users'},
      {'id': '14', 'name': 'create_users'},
      {'id': '15', 'name': 'edit_users'},
      {'id': '16', 'name': 'delete_users'},
    ],
    'Roles': [
      {'id': '17', 'name': 'view_roles'},
      {'id': '18', 'name': 'create_roles'},
      {'id': '19', 'name': 'edit_roles'},
      {'id': '20', 'name': 'delete_roles'},
    ],
    'Reports': [
      {'id': '21', 'name': 'view_reports'},
      {'id': '22', 'name': 'export_reports'},
    ],
  };

  @override
  void initState() {
    super.initState();
    // Populate form with role data
    _nameController.text = widget.role['name'] ?? '';
    _descriptionController.text = widget.role['description'] ?? '';
    _selectedPermissions = List<String>.from(widget.role['permissions'] ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _togglePermission(String permissionName) {
    setState(() {
      if (_selectedPermissions.contains(permissionName)) {
        _selectedPermissions.remove(permissionName);
      } else {
        _selectedPermissions.add(permissionName);
      }
    });
  }

  void _selectAllPermissions() {
    setState(() {
      _selectedPermissions = _permissionCategories.values
          .expand((list) => list.map((p) => p['name']!))
          .toList();
    });
  }

  void _deselectAllPermissions() {
    setState(() {
      _selectedPermissions.clear();
    });
  }

  void _selectCategoryPermissions(String category) {
    setState(() {
      final permissions = _permissionCategories[category]?.map((p) => p['name']!).toList() ?? [];
      for (var perm in permissions) {
        if (!_selectedPermissions.contains(perm)) {
          _selectedPermissions.add(perm);
        }
      }
    });
  }

  void _deselectCategoryPermissions(String category) {
    setState(() {
      final permissions = _permissionCategories[category]?.map((p) => p['name']!).toList() ?? [];
      _selectedPermissions.removeWhere((p) => permissions.contains(p));
    });
  }

  void _updateRole() {
    // Validate fields
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter a role name', Colors.red);
      return;
    }
    if (_selectedPermissions.isEmpty) {
      _showSnackBar('Please select at least one permission', Colors.red);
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
      widget.onRoleUpdated();
      
      _showSnackBar('Role updated successfully', Colors.green);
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

  String _formatPermissionName(String name) {
    return name.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 800,
        constraints: const BoxConstraints(
          maxHeight: 700,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Role',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Role Name and Description Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Role Name', true),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _nameController,
                                decoration: _buildInputDecoration('e.g., Manager, Accountant'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Description', false),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _descriptionController,
                                maxLines: 1,
                                decoration: _buildInputDecoration('Brief description of this role'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Permissions Section
                    Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Assign Permissions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const Text(
                              ' *',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: _selectAllPermissions,
                              icon: const Icon(Icons.check_box, size: 16),
                              label: const Text('Select All'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                textStyle: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: _deselectAllPermissions,
                              icon: const Icon(Icons.check_box_outline_blank, size: 16),
                              label: const Text('Deselect All'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                textStyle: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Permission Categories
                    Container(
                      constraints: const BoxConstraints(
                        maxHeight: 350,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: _permissionCategories.entries.map((entry) {
                            return _buildPermissionCategory(
                              entry.key,
                              entry.value,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Selected: ${_selectedPermissions.length} permission(s)',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _updateRole,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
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
                            Icon(Icons.save, size: 18),
                            SizedBox(width: 8),
                            Text('Update Role'),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionCategory(String category, List<Map<String, String>> permissions) {
    final isAllSelected = permissions.every((p) => _selectedPermissions.contains(p['name']));
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAllSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: 16,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$category Permissions',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _selectCategoryPermissions(category),
                    icon: const Icon(Icons.check_box, size: 14),
                    label: const Text('Select All'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 4),
                  OutlinedButton.icon(
                    onPressed: () => _deselectCategoryPermissions(category),
                    icon: const Icon(Icons.check_box_outline_blank, size: 14),
                    label: const Text('Deselect All'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: permissions.map((permission) {
              final isSelected = _selectedPermissions.contains(permission['name']);
              return FilterChip(
                label: Text(
                  _formatPermissionName(permission['name']!),
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => _togglePermission(permission['name']!),
                backgroundColor: const Color(0xFFFFFFFF),
                selectedColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: BorderSide(
                    color: isSelected 
                        ? const Color(0xFF2563EB) 
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, bool required) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }
}
