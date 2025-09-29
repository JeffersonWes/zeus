import 'package:flutter/material.dart';
import '../../../../core/models/request_model.dart';

class ApprovalDialog extends StatefulWidget {
  final Request request;
  final bool isApproval;
  final Function(String comments) onSubmit;

  const ApprovalDialog({
    super.key,
    required this.request,
    required this.isApproval,
    required this.onSubmit,
  });

  @override
  State<ApprovalDialog> createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<ApprovalDialog> {
  final _commentsController = TextEditingController();

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            widget.isApproval ? Icons.check_circle : Icons.cancel,
            color: widget.isApproval ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Text(widget.isApproval ? 'Approve Request' : 'Reject Request'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Request summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.request.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Student: ${widget.request.studentName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Comments field
          Text(
            widget.isApproval ? 'Comments (Optional)' : 'Reason for Rejection *',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentsController,
            decoration: InputDecoration(
              hintText: widget.isApproval
                  ? 'Add any comments...'
                  : 'Please provide a reason for rejection',
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!widget.isApproval && _commentsController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please provide a reason for rejection'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            widget.onSubmit(_commentsController.text.trim());
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.isApproval ? Colors.green : Colors.red,
          ),
          child: Text(widget.isApproval ? 'Approve' : 'Reject'),
        ),
      ],
    );
  }
}
