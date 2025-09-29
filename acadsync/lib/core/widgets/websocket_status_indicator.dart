import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/websocket_service.dart';
import '../services/websocket_provider.dart';

/// Widget to display WebSocket connection status
class WebSocketStatusIndicator extends ConsumerWidget {
  const WebSocketStatusIndicator({
    super.key,
    this.showLabel = true,
    this.size = 12,
  });

  final bool showLabel;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(webSocketStateProvider);

    return stateAsync.when(
      data: (state) => _buildIndicator(context, state),
      loading: () => _buildIndicator(context, WebSocketState.connecting),
      error: (_, __) => _buildIndicator(context, WebSocketState.error),
    );
  }

  Widget _buildIndicator(BuildContext context, WebSocketState state) {
    final theme = Theme.of(context);
    
    Color color;
    IconData icon;
    String label;

    switch (state) {
      case WebSocketState.connected:
        color = Colors.green;
        icon = Icons.cloud_done;
        label = 'Connected';
        break;
      case WebSocketState.connecting:
        color = Colors.orange;
        icon = Icons.cloud_sync;
        label = 'Connecting...';
        break;
      case WebSocketState.reconnecting:
        color = Colors.orange;
        icon = Icons.cloud_sync;
        label = 'Reconnecting...';
        break;
      case WebSocketState.disconnected:
        color = Colors.grey;
        icon = Icons.cloud_off;
        label = 'Offline';
        break;
      case WebSocketState.error:
        color = Colors.red;
        icon = Icons.cloud_off;
        label = 'Connection Error';
        break;
    }

    if (!showLabel) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Snackbar to show WebSocket connection status changes
class WebSocketStatusSnackbar extends ConsumerStatefulWidget {
  const WebSocketStatusSnackbar({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WebSocketStatusSnackbar> createState() =>
      _WebSocketStatusSnackbarState();
}

class _WebSocketStatusSnackbarState
    extends ConsumerState<WebSocketStatusSnackbar> {
  WebSocketState? _previousState;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<WebSocketState>>(
      webSocketStateProvider,
      (previous, next) {
        next.whenData((state) {
          if (_previousState != null && _previousState != state) {
            _showStatusSnackbar(context, state);
          }
          _previousState = state;
        });
      },
    );

    return widget.child;
  }

  void _showStatusSnackbar(BuildContext context, WebSocketState state) {
    String message;
    Color backgroundColor;
    IconData icon;

    switch (state) {
      case WebSocketState.connected:
        message = 'Connected to server';
        backgroundColor = Colors.green;
        icon = Icons.cloud_done;
        break;
      case WebSocketState.disconnected:
        message = 'Disconnected from server';
        backgroundColor = Colors.grey;
        icon = Icons.cloud_off;
        break;
      case WebSocketState.reconnecting:
        message = 'Reconnecting to server...';
        backgroundColor = Colors.orange;
        icon = Icons.cloud_sync;
        break;
      case WebSocketState.error:
        message = 'Connection error';
        backgroundColor = Colors.red;
        icon = Icons.error_outline;
        break;
      case WebSocketState.connecting:
        return; // Don't show snackbar for connecting state
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
