// lib/widgets/edit_member_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EditMemberModal extends StatefulWidget {
  final Map<String, dynamic> member;

  /// Called with the updated member data right before the modal closes,
  /// so the parent page can refresh its list/details.
  final ValueChanged<Map<String, dynamic>> onMemberUpdated;

  const EditMemberModal({
    super.key,
    required this.member,
    required this.onMemberUpdated,
  });

  @override
  State<EditMemberModal> createState() => _EditMemberModalState();
}

class _EditMemberModalState extends State<EditMemberModal> {
  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  
  // Form state
  DateTime? _selectedJoinDate;
  String _selectedStatus = 'Active';
  String _selectedLinkedUser = '';
  bool _isLoading = false;

  // Mock available users for linking
  final List<Map<String, dynamic>> _availableUsers = [
    {'id': '1', 'name': 'John Doe', 'email': 'john@example.com'},
    {'id': '2', 'name': 'Jane Smith', 'email': 'jane@example.com'},
    {'id': '3', 'name': 'Michael Brown', 'email': 'michael@example.com'},
  ];

  @override
  void initState() {
    super.initState();
    // Populate form with member data
    _nameController.text = widget.member['name'] ?? '';
    _emailController.text = widget.member['email'] ?? '';
    _phoneController.text = widget.member['phone'] ?? '';
    _addressController.text = widget.member['address'] ?? '';
    _selectedJoinDate = widget.member['join_date'] ?? DateTime.now();
    _selectedStatus = widget.member['status'] ?? 'Active';
    _selectedLinkedUser = widget.member['linked_user'] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _updateMember() {
    // Validate fields
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter member name', Colors.red);
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      _showSnackBar('Please enter email address', Colors.red);
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      _showSnackBar('Please enter phone number', Colors.red);
      return;
    }
    if (_selectedJoinDate == null) {
      _showSnackBar('Please select join date', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // Update member object
      final updatedMember = {
        ...widget.member,
        'id': widget.member['id'],
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'join_date': _selectedJoinDate!,
        'status': _selectedStatus,
        'address': _addressController.text.trim().isEmpty ? 'N/A' : _addressController.text.trim(),
        'linked_user': _selectedLinkedUser.isNotEmpty ? _selectedLinkedUser : null,
        'total_shares_balance': widget.member['total_shares_balance'] ?? 0.0,
        'total_savings_balance': widget.member['total_savings_balance'] ?? 0.0,
        'member_number': widget.member['member_number'] ?? '',
      };

      // Capture navigator/messenger before closing the dialog.
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);

      // Close modal and notify parent with the updated member data.
      navigator.pop();
      widget.onMemberUpdated(updatedMember);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Member updated successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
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

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedJoinDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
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
        _selectedJoinDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      // Slimmer side insets give the form more room on small screens.
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        // Fill the available dialog width, capped at 600 so the form never
        // overflows horizontally on small screens.
        width: double.maxFinite,
        constraints: const BoxConstraints(
          maxWidth: 600,
          maxHeight: 650,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit Member',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Form
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Personal Information Section
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Name and Email (stacks vertically on narrow screens)
                    _buildFieldRow([
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Full Name', true),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _nameController,
                            decoration: _buildInputDecoration('Enter full name'),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Email', true),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration('Enter email address'),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 12),

                    // Password and Phone (stacks vertically on narrow screens)
                    _buildFieldRow([
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _buildLabel('New Password', false),
                              const SizedBox(width: 8),
                              const Flexible(
                                child: Text(
                                  '(leave blank to keep current)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: _buildInputDecoration('Enter new password'),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Phone', true),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _buildInputDecoration('e.g. +255 7XX XXX XXX'),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 16),

                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 16),

                    // Membership Details Section
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Membership Details',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Join Date and Status (stacks vertically on narrow screens)
                    _buildFieldRow([
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Join Date', true),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: _selectDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                                borderRadius: BorderRadius.circular(8),
                                color: const Color(0xFFF8FAFC),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      _selectedJoinDate != null
                                          ? DateFormat('yyyy-MM-dd').format(_selectedJoinDate!)
                                          : 'Select date',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _selectedJoinDate != null
                                            ? const Color(0xFF0F172A)
                                            : const Color(0xFF94A3B8),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Status', false),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedStatus,
                            decoration: _buildDropdownDecoration(),
                            items: const [
                              DropdownMenuItem(
                                value: 'Active',
                                child: Text('Active'),
                              ),
                              DropdownMenuItem(
                                value: 'Inactive',
                                child: Text('Inactive'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedStatus = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 12),

                    // Address
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Address', false),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _addressController,
                          maxLines: 2,
                          decoration: _buildInputDecoration('Enter address'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 16),

                    // Link to User Section
                    Row(
                      children: [
                        const Icon(
                          Icons.link,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Link to User (Optional)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Link this member to a system user account. This allows the user to access the member portal.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Link User Account', false),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedLinkedUser.isEmpty ? null : _selectedLinkedUser,
                          decoration: _buildDropdownDecoration(),
                          hint: const Text(
                            'No user linked',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: '',
                              child: Text('No user linked (member only)'),
                            ),
                            ..._availableUsers.map((user) {
                              return DropdownMenuItem<String>(
                                value: user['id'],
                                child: Text(
                                  '${user['name']} (${user['email']})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedLinkedUser = value ?? '';
                            });
                          },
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

            // Actions — Wrap never overflows, it flows to a new line instead.
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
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
                ElevatedButton(
                  onPressed: _isLoading ? null : _updateMember,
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
                            Icon(Icons.check, size: 18),
                            SizedBox(width: 8),
                            Text('Update Member'),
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

  // Helper methods

  /// Lays out form fields side-by-side on wide dialogs and stacks them
  /// vertically when the dialog is narrow, preventing horizontal overflow.
  Widget _buildFieldRow(List<Widget> children) {
    return LayoutBuilder(builder: (context, constraints) {
      final bool isNarrow = constraints.maxWidth < 420;
      if (isNarrow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        );
      }
      return Row(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: children[i]),
          ],
        ],
      );
    });
  }

  Widget _buildLabel(String text, bool required) {
    return Row(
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

  InputDecoration _buildDropdownDecoration() {
    return InputDecoration(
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }
}