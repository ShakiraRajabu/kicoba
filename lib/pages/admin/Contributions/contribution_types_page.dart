// lib/pages/admin/Contributions/contribution_types_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'create_contribution_type_modal.dart';
import 'edit_contribution_type_modal.dart';
import 'delete_contribution_type_modal.dart';
import 'view_contribution_type_modal.dart';

class ContributionTypesPage extends StatefulWidget {
  const ContributionTypesPage({super.key});

  @override
  State<ContributionTypesPage> createState() => _ContributionTypesPageState();
}

class _ContributionTypesPageState extends State<ContributionTypesPage> {
  List<Map<String, dynamic>> _contributionTypes = [];
  Map<String, dynamic>? _selectedType;

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    _contributionTypes = [
      {
        'id': '1',
        'name': 'Monthly Savings',
        'amount_per_unit': 50000,
        'min_amount': 50000,
        'status': 'Active',
        'description': 'Regular monthly savings contribution',
        'contributors': 45,
        'collected': 2250000,
      },
      {
        'id': '2',
        'name': 'Share Capital',
        'amount_per_unit': 100000,
        'min_amount': 100000,
        'status': 'Active',
        'description': 'Share capital for membership',
        'contributors': 32,
        'collected': 3200000,
      },
      {
        'id': '3',
        'name': 'Emergency Fund',
        'amount_per_unit': 25000,
        'min_amount': 25000,
        'status': 'Active',
        'description': 'Emergency fund contributions',
        'contributors': 28,
        'collected': 700000,
      },
      {
        'id': '4',
        'name': 'Welfare Contribution',
        'amount_per_unit': 30000,
        'min_amount': 30000,
        'status': 'Inactive',
        'description': 'Welfare and social support',
        'contributors': 15,
        'collected': 450000,
      },
    ];
    setState(() {});
  }

  void _showCreateTypeModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateContributionTypeModal(
        onTypeCreated: () {
          _loadMockData();
        },
      ),
    );
  }

  void _showEditTypeModal(Map<String, dynamic> type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditContributionTypeModal(
        type: type,
        onTypeUpdated: () {
          _loadMockData();
        },
      ),
    );
  }

  void _showDeleteTypeModal(Map<String, dynamic> type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteContributionTypeModal(
        type: type,
        onTypeDeleted: () {
          _loadMockData();
        },
      ),
    );
  }

  void _showViewTypeModal(Map<String, dynamic> type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ViewContributionTypeModal(
        type: type,
      ),
    );
  }

  void _toggleStatus(Map<String, dynamic> type) {
    setState(() {
      final index = _contributionTypes.indexWhere((t) => t['id'] == type['id']);
      if (index != -1) {
        _contributionTypes[index]['status'] = 
            _contributionTypes[index]['status'] == 'Active' ? 'Inactive' : 'Active';
      }
    });
  }

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Header
        _buildPageHeader(),
        const SizedBox(height: 16),
        
        // Types Grid
        _buildTypesGrid(),
      ],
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contribution Types',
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
                        ' / Contributions / Types',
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
          ElevatedButton.icon(
            onPressed: _showCreateTypeModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Contribution Type'),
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
    );
  }

  Widget _buildTypesGrid() {
    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.all(0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.9,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _contributionTypes.length,
        itemBuilder: (context, index) {
          final type = _contributionTypes[index];
          return _buildTypeCard(type);
        },
      ),
    );
  }

  Widget _buildTypeCard(Map<String, dynamic> type) {
    final isActive = type['status'] == 'Active';
    final hasMinAmount = type['min_amount'] != null && type['min_amount'] > 0;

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
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.folder_outlined,
                    size: 16,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    type['name'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditTypeModal(type);
                    } else if (value == 'delete') {
                      _showDeleteTypeModal(type);
                    }
                  },
                  icon: const Icon(Icons.more_vert, size: 18, color: Color(0xFF94A3B8)),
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
          
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          
          // Card Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.attach_money,
                      size: 32,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Amount
                  Text(
                    hasMinAmount 
                        ? _formatCurrency(type['min_amount'])
                        : 'Any Amount',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive 
                          ? Colors.green.withOpacity(0.1) 
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Type',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isActive ? Colors.green.shade700 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Details
                  _buildDetailRow('Amount per Unit', 'TSh ${_formatCurrency(type['amount_per_unit'])}'),
                  _buildDetailRow('Total Contributors', '${type['contributors']} members'),
                  _buildDetailRow('Total Collected', 'TZS ${_formatCurrency(type['collected'])}'),
                  _buildDetailRow('Status', type['status'], isStatus: true),
                  _buildDetailRow('Description', type['description']?.length > 30 
                      ? '${type['description'].substring(0, 30)}...' 
                      : type['description'] ?? 'N/A'),
                ],
              ),
            ),
          ),
          
          // Card Footer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              border: Border(
                top: BorderSide(
                  color: const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showViewTypeModal(type),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _showEditTypeModal(type),
                  icon: const Icon(Icons.edit, size: 16, color: Color(0xFF2563EB)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Edit Type',
                ),
                IconButton(
                  onPressed: () => _toggleStatus(type),
                  icon: Icon(
                    isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
                    size: 16,
                    color: isActive ? Colors.orange : Colors.green,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: isActive ? 'Deactivate' : 'Activate',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),
          isStatus
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: value == 'Active' 
                        ? Colors.green.withOpacity(0.1) 
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: value == 'Active' 
                          ? Colors.green.shade700 
                          : Colors.grey.shade700,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
        ],
      ),
    );
  }
}