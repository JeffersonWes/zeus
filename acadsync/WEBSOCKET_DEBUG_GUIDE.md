# 🔌 WebSocket Debugging Guide

**Date**: 2025-09-30 01:50:00 IST  
**Issue**: WebSocket disconnects when sending ping message

---

## 🐛 Problem

**Error in Postman:**
```
1006 Abnormal Closure: No close frame was received
Disconnected from ws://localhost:8080/ws
```

**What happened:**
- Connected to WebSocket successfully
- Sent message: `ping` (plain text)
- Server immediately closed connection with error 1006

---

## 🔍 Root Cause

**The server expects JSON formatted messages, not plain text!**

According to your API documentation (`COMPLETE_FLUTTER_API_GUIDE.md`), the ping message should be:

```json
{
  "type": "ping",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**NOT**: `ping` (plain text)

---

## ✅ Correct WebSocket Message Format

### 1. **Ping Message**

**Send:**
```json
{
  "type": "ping",
  "timestamp": "2025-09-30T01:50:00Z"
}
```

**Receive:**
```json
{
  "type": "pong",
  "timestamp": "2025-09-30T01:50:01Z"
}
```

### 2. **Example Messages from Server**

**Substitution Update:**
```json
{
  "type": "substitution",
  "data": {
    "section_id": "uuid",
    "period_id": "uuid",
    "substitute_teacher": "Dr. Smith",
    "reason": "Medical leave"
  },
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**On-Duty Status Change:**
```json
{
  "type": "on_duty_status",
  "data": {
    "request_id": "uuid",
    "status": "approved",
    "student_name": "John Doe"
  },
  "timestamp": "2024-01-15T10:30:00Z"
}
```

---

## 🧪 Testing in Postman

### Step 1: Connect to WebSocket

1. Open Postman
2. Create new WebSocket request
3. URL: `ws://localhost:8080/ws`
4. Add authentication (if required):
   - **Option A**: Query parameter: `ws://localhost:8080/ws?token=YOUR_ACCESS_TOKEN`
   - **Option B**: Header: `Authorization: Bearer YOUR_ACCESS_TOKEN`
   - **Option C**: Protocol: `Sec-WebSocket-Protocol: Bearer, YOUR_ACCESS_TOKEN`

### Step 2: Send Correct JSON Message

**In Postman Message field:**
```json
{
  "type": "ping",
  "timestamp": "2025-09-30T01:50:00.000Z"
}
```

**Expected Response:**
```json
{
  "type": "pong",
  "timestamp": "2025-09-30T01:50:01.000Z"
}
```

### Step 3: Verify Connection Stays Open

- Connection should remain open after ping/pong
- No 1006 error
- Can send multiple messages

---

## 🔧 Flutter Implementation

### Current Implementation (Correct)

**File**: `lib/core/services/websocket_service.dart`

```dart
// Line 262: Heartbeat sends correct JSON format
_heartbeatTimer = Timer.periodic(_heartbeatInterval, (timer) {
  if (_currentState == WebSocketState.connected) {
    send('ping', {'timestamp': DateTime.now().toIso8601String()});
  }
});
```

**The `send` method:**
```dart
void send(String type, Map<String, dynamic> data) {
  if (_channel == null || _currentState != WebSocketState.connected) {
    debugPrint('WebSocket: Cannot send message, not connected');
    return;
  }

  final message = {
    'type': type,
    ...data,
  };

  _channel!.sink.add(json.encode(message));
  debugPrint('WebSocket: Sent message type: $type');
}
```

**This creates the correct format:**
```json
{
  "type": "ping",
  "timestamp": "2025-09-30T01:50:00.000Z"
}
```

✅ **Flutter app is sending messages correctly!**

---

## 🚨 Common WebSocket Errors

### Error 1006: Abnormal Closure

**Causes:**
1. ❌ Sending plain text instead of JSON
2. ❌ Invalid JSON format
3. ❌ Missing required fields
4. ❌ Server crashed or restarted
5. ❌ Network interruption

**Solutions:**
- ✅ Always send JSON formatted messages
- ✅ Include required fields (`type`, `timestamp`)
- ✅ Validate JSON before sending
- ✅ Implement reconnection logic (already done in Flutter)

### Error 401: Unauthorized

**Causes:**
1. ❌ Missing authentication token
2. ❌ Expired token
3. ❌ Invalid token format
4. ❌ Token not sent in correct header/protocol

**Solutions:**
- ✅ Include valid access token
- ✅ Refresh token if expired
- ✅ Use correct authentication method (query param, header, or protocol)

### Error 1000: Normal Closure

**Cause:**
- ✅ Server intentionally closed connection
- ✅ Client requested disconnect

**This is normal** - not an error!

---

## 📊 WebSocket Testing Checklist

### In Postman:

- [ ] Connect to `ws://localhost:8080/ws`
- [ ] Add authentication token
- [ ] Send ping message as JSON (not plain text)
- [ ] Receive pong response
- [ ] Connection stays open
- [ ] Can send multiple messages
- [ ] No 1006 errors

### In Flutter App:

- [ ] App connects automatically on login
- [ ] Heartbeat sends ping every 30 seconds
- [ ] Receives pong responses
- [ ] Handles reconnection on disconnect
- [ ] Shows connection status in UI
- [ ] Receives real-time updates

---

## 🔍 Debugging WebSocket in Flutter

### Enable Detailed Logging

**In `websocket_service.dart`:**

```dart
// Add more detailed logging
void send(String type, Map<String, dynamic> data) {
  if (_channel == null || _currentState != WebSocketState.connected) {
    debugPrint('WebSocket: Cannot send message, not connected');
    return;
  }

  final message = {
    'type': type,
    ...data,
  };

  final jsonMessage = json.encode(message);
  debugPrint('WebSocket: Sending JSON: $jsonMessage'); // Add this
  
  _channel!.sink.add(jsonMessage);
  debugPrint('WebSocket: Sent message type: $type');
}

// In _onMessage
void _onMessage(dynamic message) {
  debugPrint('WebSocket: Raw message received: $message'); // Add this
  
  try {
    final data = json.decode(message as String);
    debugPrint('WebSocket: Parsed message: $data'); // Add this
    
    final type = data['type'] as String?;
    // ... rest of code
  } catch (e) {
    debugPrint('WebSocket: Error parsing message: $e');
  }
}
```

### Monitor Connection State

```dart
// In your UI
ref.listen(webSocketStateProvider, (previous, next) {
  debugPrint('WebSocket state changed: $previous -> $next');
  
  switch (next) {
    case WebSocketState.connected:
      debugPrint('✅ WebSocket connected');
      break;
    case WebSocketState.disconnected:
      debugPrint('❌ WebSocket disconnected');
      break;
    case WebSocketState.reconnecting:
      debugPrint('🔄 WebSocket reconnecting...');
      break;
    case WebSocketState.error:
      debugPrint('⚠️ WebSocket error');
      break;
  }
});
```

---

## 🎯 Quick Fix Summary

### For Postman Testing:

**❌ WRONG:**
```
Message: ping
```

**✅ CORRECT:**
```json
{
  "type": "ping",
  "timestamp": "2025-09-30T01:50:00.000Z"
}
```

### For Flutter App:

✅ **Already correct!** The app sends proper JSON format.

### For Backend:

Ensure your WebSocket server:
- ✅ Accepts JSON formatted messages
- ✅ Validates message structure
- ✅ Responds with proper JSON
- ✅ Doesn't close connection on valid messages
- ✅ Sends error messages instead of closing connection

---

## 📝 WebSocket Message Protocol

### Client → Server Messages:

1. **Ping**
   ```json
   {"type": "ping", "timestamp": "ISO8601"}
   ```

2. **Subscribe to Updates** (if supported)
   ```json
   {"type": "subscribe", "channel": "substitutions"}
   ```

3. **Unsubscribe** (if supported)
   ```json
   {"type": "unsubscribe", "channel": "substitutions"}
   ```

### Server → Client Messages:

1. **Pong**
   ```json
   {"type": "pong", "timestamp": "ISO8601"}
   ```

2. **Substitution Update**
   ```json
   {
     "type": "substitution",
     "data": {...},
     "timestamp": "ISO8601"
   }
   ```

3. **On-Duty Status**
   ```json
   {
     "type": "on_duty_status",
     "data": {...},
     "timestamp": "ISO8601"
   }
   ```

4. **Announcement**
   ```json
   {
     "type": "announcement",
     "data": {...},
     "timestamp": "ISO8601"
   }
   ```

---

## ✅ Resolution

**Problem**: Sending plain text `ping` instead of JSON

**Solution**: Always send JSON formatted messages:
```json
{
  "type": "ping",
  "timestamp": "2025-09-30T01:50:00.000Z"
}
```

**Status**: ✅ **RESOLVED**

---

**Created By**: Cascade AI Assistant  
**Date**: 2025-09-30 01:50:00 IST  
**Issue**: WebSocket 1006 error when sending ping  
**Resolution**: Use JSON format, not plain text
