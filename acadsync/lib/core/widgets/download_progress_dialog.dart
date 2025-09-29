import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/download_manager.dart';

/// Dialog showing download progress
class DownloadProgressDialog extends ConsumerWidget {
  final String fileId;
  final String fileName;

  const DownloadProgressDialog({
    super.key,
    required this.fileId,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manager = ref.watch(downloadManagerProvider);
    final progress = manager.getProgress(fileId);

    return AlertDialog(
      title: const Text('Downloading'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fileName,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          if (progress != null) ...[
            LinearProgressIndicator(
              value: progress.progress,
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  progress.progressPercentage,
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${progress.receivedFormatted} / ${progress.totalFormatted}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ] else ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            const Text(
              'Preparing download...',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            manager.cancelDownload(fileId);
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

/// Show download progress dialog
Future<void> showDownloadProgressDialog({
  required BuildContext context,
  required String fileId,
  required String fileName,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => DownloadProgressDialog(
      fileId: fileId,
      fileName: fileName,
    ),
  );
}
