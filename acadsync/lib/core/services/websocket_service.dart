import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../constants/api_constants.dart';
import 'storage_service.dart';

/// WebSocket connection states
enum WebSocketState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

/// WebSocket event types
class WebSocketEvent {
  final String type;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  WebSocketEvent({
    required this.type,
    required this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory WebSocketEvent.fromJson(Map<String, dynamic> json) {
    return WebSocketEvent(
      type: json['type'] as String,
      data: json['data'] as Map<String, dynamic>,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'data': data,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// WebSocket service for real-time communication
class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  Timer? _connectionTimeoutTimer;
  
  final _stateController = StreamController<WebSocketState>.broadcast();
  final _eventController = StreamController<WebSocketEvent>.broadcast();
  final _messageQueue = <Map<String, dynamic>>[];

  WebSocketState _currentState = WebSocketState.disconnected;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 3);
  static const Duration _heartbeatInterval = Duration(seconds: 30);
  static const Duration _connectionTimeout = Duration(seconds: 10);

  String? _accessToken;
  bool _isManualDisconnect = false;

  /// Stream of WebSocket connection states
  Stream<WebSocketState> get stateStream => _stateController.stream;

  /// Stream of WebSocket events
  Stream<WebSocketEvent> get eventStream => _eventController.stream;

  /// Current connection state
  WebSocketState get currentState => _currentState;

  /// Check if connected
  bool get isConnected => _currentState == WebSocketState.connected;

  /// Initialize and connect to WebSocket
  Future<void> connect() async {
    if (_currentState == WebSocketState.connected ||
        _currentState == WebSocketState.connecting) {
      debugPrint('WebSocket: Already connected or connecting');
      return;
    }

    try {
      _isManualDisconnect = false;
      _updateState(WebSocketState.connecting);

      // Get access token
      _accessToken = await StorageService.getAccessToken();
      if (_accessToken == null || _accessToken!.isEmpty) {
        throw Exception('No access token available');
      }

      // Determine WebSocket URL based on environment
      final wsUrl = kDebugMode ? ApiConstants.wsUrlDev : ApiConstants.wsUrlProd;
      final uri = Uri.parse(wsUrl);
      
      debugPrint('WebSocket: Connecting to $uri with Authorization header');

      // Create WebSocket connection with Authorization header (like Postman)
      _channel = IOWebSocketChannel.connect(
        uri,
        headers: {
          'Authorization': 'Bearer $_accessToken',
        },
      );

      // Start connection timeout
      _startConnectionTimeout();

      // Listen to messages
      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );

      // Wait for connection to be established
      await Future.delayed(const Duration(milliseconds: 500));
      
      _cancelConnectionTimeout();
      _updateState(WebSocketState.connected);
      _reconnectAttempts = 0;
      
      // Start heartbeat
      _startHeartbeat();
      
      // Send queued messages
      _sendQueuedMessages();
      
      debugPrint('WebSocket: Connected successfully');
    } catch (e) {
      debugPrint('WebSocket: Connection error: $e');
      _updateState(WebSocketState.error);
      _scheduleReconnect();
    }
  }

  /// Disconnect from WebSocket
  void disconnect() {
    debugPrint('WebSocket: Disconnecting');
    _isManualDisconnect = true;
    _cleanup();
    _updateState(WebSocketState.disconnected);
  }

  /// Send a message through WebSocket
  void send(String type, Map<String, dynamic> data) {
    final message = {
      'type': type,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (_currentState == WebSocketState.connected && _channel != null) {
      try {
        _channel!.sink.add(jsonEncode(message));
        debugPrint('WebSocket: Sent message type: $type');
      } catch (e) {
        debugPrint('WebSocket: Error sending message: $e');
        _queueMessage(message);
      }
    } else {
      debugPrint('WebSocket: Not connected, queueing message');
      _queueMessage(message);
    }
  }

  /// Subscribe to specific event type
  Stream<WebSocketEvent> on(String eventType) {
    return eventStream.where((event) => event.type == eventType);
  }

  /// Handle incoming messages
  void _onMessage(dynamic message) {
    try {
      debugPrint('WebSocket: Raw message received: $message');
      
      // Decode JSON
      final decoded = jsonDecode(message as String);
      
      // Check if decoded is a Map
      if (decoded is! Map<String, dynamic>) {
        debugPrint('WebSocket: Invalid message format - expected Map, got ${decoded.runtimeType}');
        return;
      }
      
      final data = decoded;
      debugPrint('WebSocket: Parsed message: $data');
      
      final event = WebSocketEvent.fromJson(data);
      
      debugPrint('WebSocket: Received event: ${event.type}');
      
      // Handle heartbeat response
      if (event.type == 'pong') {
        debugPrint('WebSocket: Heartbeat acknowledged');
        return;
      }
      
      // Emit event to listeners
      _eventController.add(event);
    } catch (e, stackTrace) {
      debugPrint('WebSocket: Error parsing message: $e');
      debugPrint('WebSocket: Stack trace: $stackTrace');
      debugPrint('WebSocket: Message was: $message');
    }
  }

  /// Handle WebSocket errors
  void _onError(dynamic error) {
    debugPrint('WebSocket: Error occurred: $error');
    _updateState(WebSocketState.error);
    
    if (!_isManualDisconnect) {
      _scheduleReconnect();
    }
  }

  /// Handle WebSocket connection closed
  void _onDone() {
    debugPrint('WebSocket: Connection closed');
    
    if (_currentState == WebSocketState.connected) {
      _updateState(WebSocketState.disconnected);
    }
    
    if (!_isManualDisconnect) {
      _scheduleReconnect();
    }
  }

  /// Update connection state
  void _updateState(WebSocketState newState) {
    if (_currentState != newState) {
      _currentState = newState;
      _stateController.add(newState);
      debugPrint('WebSocket: State changed to $newState');
    }
  }

  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    if (_isManualDisconnect) return;
    
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('WebSocket: Max reconnect attempts reached');
      _updateState(WebSocketState.error);
      return;
    }

    _reconnectAttempts++;
    _updateState(WebSocketState.reconnecting);
    
    final delay = _reconnectDelay * _reconnectAttempts;
    debugPrint('WebSocket: Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempts)');
    
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      debugPrint('WebSocket: Attempting reconnection...');
      connect();
    });
  }

  /// Start heartbeat to keep connection alive
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (timer) {
      if (_currentState == WebSocketState.connected) {
        send('ping', {'timestamp': DateTime.now().toIso8601String()});
      }
    });
  }

  /// Start connection timeout timer
  void _startConnectionTimeout() {
    _connectionTimeoutTimer?.cancel();
    _connectionTimeoutTimer = Timer(_connectionTimeout, () {
      if (_currentState == WebSocketState.connecting) {
        debugPrint('WebSocket: Connection timeout');
        _updateState(WebSocketState.error);
        _cleanup();
        _scheduleReconnect();
      }
    });
  }

  /// Cancel connection timeout timer
  void _cancelConnectionTimeout() {
    _connectionTimeoutTimer?.cancel();
    _connectionTimeoutTimer = null;
  }

  /// Queue message for later sending
  void _queueMessage(Map<String, dynamic> message) {
    _messageQueue.add(message);
    debugPrint('WebSocket: Message queued (${_messageQueue.length} in queue)');
  }

  /// Send all queued messages
  void _sendQueuedMessages() {
    if (_messageQueue.isEmpty) return;
    
    debugPrint('WebSocket: Sending ${_messageQueue.length} queued messages');
    
    for (final message in List.from(_messageQueue)) {
      try {
        _channel?.sink.add(jsonEncode(message));
        _messageQueue.remove(message);
      } catch (e) {
        debugPrint('WebSocket: Error sending queued message: $e');
        break;
      }
    }
  }

  /// Clean up resources
  void _cleanup() {
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    _connectionTimeoutTimer?.cancel();
    
    try {
      _channel?.sink.close(status.normalClosure);
    } catch (e) {
      debugPrint('WebSocket: Error closing channel: $e');
    }
    
    _channel = null;
  }

  /// Dispose and clean up all resources
  void dispose() {
    debugPrint('WebSocket: Disposing service');
    _isManualDisconnect = true;
    _cleanup();
    _messageQueue.clear();
    _stateController.close();
    _eventController.close();
  }

  /// Reset reconnection attempts (useful after successful reconnection)
  void resetReconnectAttempts() {
    _reconnectAttempts = 0;
  }

  /// Update access token (e.g., after token refresh)
  Future<void> updateToken(String newToken) async {
    _accessToken = newToken;
    
    // Reconnect with new token if currently connected
    if (_currentState == WebSocketState.connected) {
      debugPrint('WebSocket: Reconnecting with new token');
      disconnect();
      await Future.delayed(const Duration(milliseconds: 500));
      await connect();
    }
  }
}
