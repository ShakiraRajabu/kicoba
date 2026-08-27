// lib/pages/admin/Contributions/delete_contribution_type_modal.dart
import 'package:flutter/material.dart';

class DeleteContributionTypeModal extends StatefulWidget {
  final Map<String, dynamic> type;
  final VoidCallback onTypeDeleted;

  const DeleteContributionTypeModal({
    super.key,
    required this.type,
    required this.onTypeDeleted,
  });

  @override
  State<DeleteContributionTypeModal> createState() =>
      _DeleteContributionTypeModalState();
}

class _DeleteContributionTypeModalState
    extends State<DeleteContributionTypeModal> {
  bool _isLoading = false;

  void _delete() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context);
      widget.onTypeDeleted();
      _showSnackBar('Contribution type deleted successfully', Colors.green);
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
    final hasContributors = ((widget.type['contributors'] ?? 0) as num) > 0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  size: 48, color: Colors.red),
            ),
            const SizedBox(height: 16),
            const Text(
              'Delete Contribution Type',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasContributors
                  ? "'${widget.type['name']}' has active contributors. Deleting it may affect their records."
                  : "Are you sure you want to delete '${widget.type['name']}'? This action cannot be undone.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _delete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
