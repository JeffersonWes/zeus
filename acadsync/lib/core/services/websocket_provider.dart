import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'websocket_service.dart';

/// Provider for WebSocket service singleton
final webSocketServiceProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService();
  
  // Dispose when provider is disposed
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

/// Provider for WebSocket connection state
final webSocketStateProvider = StreamProvider<WebSocketState>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.stateStream;
});

/// Provider for WebSocket events
final webSocketEventProvider = StreamProvider<WebSocketEvent>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.eventStream;
});

/// Provider for specific event type
final webSocketEventTypeProvider = StreamProvider.family<WebSocketEvent, String>(
  (ref, eventType) {
    final service = ref.watch(webSocketServiceProvider);
    return service.on(eventType);
  },
);

/// Provider to check if WebSocket is connected
final isWebSocketConnectedProvider = Provider<bool>((ref) {
  final stateAsync = ref.watch(webSocketStateProvider);
  return stateAsync.maybeWhen(
    data: (state) => state == WebSocketState.connected,
    orElse: () => false,
  );
});

/// Provider for substitution updates via WebSocket
final substitutionUpdateStreamProvider = StreamProvider<WebSocketEvent>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.on('substitution_update');
});

/// Provider for request updates via WebSocket
final requestUpdateStreamProvider = StreamProvider<WebSocketEvent>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.on('request_update');
});

/// Provider for schedule updates via WebSocket
final scheduleUpdateStreamProvider = StreamProvider<WebSocketEvent>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.on('schedule_update');
});

/// Provider for notification events via WebSocket
final notificationStreamProvider = StreamProvider<WebSocketEvent>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.on('notification');
});
