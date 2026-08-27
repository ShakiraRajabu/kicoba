// lib/widgets/loan_applications/loan_details_modal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoanDetailsModal extends StatelessWidget {
  final Map<String, dynamic> loan;

  const LoanDetailsModal({
    super.key,
    required this.loan,
  });

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    
    switch (status) {
      case 'Pending':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange.shade700;
        icon = Icons.hourglass_empty;
        break;
      case 'Approved':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue.shade700;
        icon = Icons.thumb_up;
        break;
      case 'Disbursed':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green.shade700;
        icon = Icons.check_circle;
        break;
      case 'Completed':
        bgColor = Colors.purple.withValues(alpha: 0.1);
        textColor = Colors.purple.shade700;
        icon = Icons.done_all;
        break;
      case 'Rejected':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red.shade700;
        icon = Icons.cancel;
        break;
      case 'Defaulted':
        bgColor = Colors.grey.withValues(alpha: 0.2);
        textColor = Colors.grey.shade700;
        icon = Icons.warning;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey.shade700;
        icon = Icons.circle;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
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
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Loan Details #${loan['id']}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Loan Information
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 12,
                        children: [
                          _buildInfoItem('Member', loan['member']['full_name']),
                          _buildInfoItem('Product', loan['product']['name']),
                          _buildInfoItem('Amount Requested', 'Tsh ${_formatCurrency(loan['amount_requested'])}'),
                          _buildInfoItem('Total Payable', 'Tsh ${_formatCurrency(loan['total_payable'])}'),
                          _buildInfoItem('Outstanding Balance', 'Tsh ${_formatCurrency(loan['outstanding_balance'])}'),
                          _buildInfoItem('Status', loan['status']),
                          _buildInfoItem('Applied Date', _formatDate(loan['created_at'])),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Installment Schedule (Mock)
                    const Text(
                      'Installment Schedule',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 600,
                        child: Column(
                          children: [
                            // Header
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                border: Border(
                                  top: BorderSide(
                                    color: const Color(0xFFE2E8F0),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: const [
                                  Expanded(flex: 1, child: Text('#', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                  Expanded(flex: 2, child: Text('Due Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                  Expanded(flex: 1, child: Text('Principal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                  Expanded(flex: 1, child: Text('Interest', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                  Expanded(flex: 1, child: Text('Total Due', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                  Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                                ],
                              ),
                            ),
                            // Mock installments
                            ...List.generate(6, (index) {
                              final dueDate = DateTime.now().add(Duration(days: (index + 1) * 30));
                              final totalDue = loan['amount_requested'] / 6;
                              final statuses = ['Pending', 'Paid', 'Pending', 'Overdue', 'Pending', 'Pending'];
                              return Container(
                                padding: const EdgeInsets.all(8),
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
                                    Expanded(flex: 1, child: Text('${index + 1}', style: const TextStyle(fontSize: 11))),
                                    Expanded(flex: 2, child: Text(DateFormat('yyyy-MM-dd').format(dueDate), style: const TextStyle(fontSize: 11))),
                                    Expanded(flex: 1, child: Text(_formatCurrency(totalDue * 0.7), style: const TextStyle(fontSize: 11))),
                                    Expanded(flex: 1, child: Text(_formatCurrency(totalDue * 0.3), style: const TextStyle(fontSize: 11))),
                                    Expanded(flex: 1, child: Text(_formatCurrency(totalDue), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                                    Expanded(flex: 1, child: _buildStatusBadge(statuses[index % statuses.length])),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}