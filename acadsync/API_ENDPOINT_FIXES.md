# 🔧 API Endpoint Fixes

**Date**: 2025-09-30 01:36:00 IST  
**Status**: ⚠️ **NEEDS FIXING**

---

## 🐛 Issues Found

### 1. ❌ Invalid Endpoint: `/api/v1/requests/my`

**Error:**
```
404 http://localhost:8080/api/v1/requests/my
Data: 404 page not found
```

**Root Cause:**
- App is calling `/api/v1/requests/my` which doesn't exist on backend
- According to API documentation, there's no unified "requests" endpoint
- On-duty and leave requests have separate endpoints

**Correct Endpoints:**
- On-duty requests: `/api/v1/on-duty`
- Leave requests: `/api/v1/leave-requests`

**Files Using Wrong Endpoint:**
- `lib/features/workflow/data/datasources/workflow_api_service.dart`
  - Line 93: `@GET('/api/v1/requests/my')`
  - Line 99: `@GET('/api/v1/requests/pending-approval')`
  - Line 104: `@GET('/api/v1/requests/{id}')`
  - Line 113: `@PUT('/api/v1/requests/{id}')`

**Fix Required:**
Replace generic `/api/v1/requests/*` endpoints with specific endpoints for on-duty and leave requests.

---

### 2. ⚠️ WebSocket Authentication Error

**Error:**
```
WebSocketException: Connection to 'http://localhost:8080/ws#' was not upgraded to websocket
HTTP status code: 401
```

**Possible Causes:**
1. Backend WebSocket endpoint not accepting protocol-based authentication
2. Token format issue
3. Backend not running or WebSocket route not configured

**Current Implementation:**
```dart
_channel = WebSocketChannel.connect(
  uri,
  protocols: ['Bearer', _accessToken!],
);
```

**Alternative Authentication Methods:**
1. Query parameter: `ws://localhost:8080/ws?token=ACCESS_TOKEN`
2. Header-based (if supported by backend)

**Recommendation:**
- Check backend WebSocket implementation
- Verify token is being sent correctly
- Consider adding query parameter authentication as fallback

---

### 3. 🎨 Upload File Screen - Blank Display

**Issue:**
- Upload file screen shows only "Upload File" text
- No form fields or upload button visible

**Possible Causes:**
1. UI not rendering properly
2. Missing widgets in build method
3. Conditional rendering hiding content

**File:**
- `lib/features/files/presentation/screens/upload_file_screen.dart`

**Needs Investigation:**
- Check if form is rendering
- Verify all widgets are present
- Check for any conditional logic hiding content

---

## 📋 API Documentation Reference

### On-Duty Requests Endpoints:

```
POST   /api/v1/on-duty                    - Create request
GET    /api/v1/on-duty                    - List requests
PUT    /api/v1/on-duty/{id}/approve/tutor - Approve by tutor
PUT    /api/v1/on-duty/{id}/approve/hod   - Approve by HOD
PUT    /api/v1/on-duty/{id}/reject        - Reject request
PUT    /api/v1/on-duty/{id}               - Update request
DELETE /api/v1/on-duty/{id}               - Delete request
```

### Leave Requests Endpoints:

```
POST   /api/v1/leave-requests              - Create request
GET    /api/v1/leave-requests              - List requests
PUT    /api/v1/leave-requests/{id}/status  - Update status
PUT    /api/v1/leave-requests/{id}         - Update request
DELETE /api/v1/leave-requests/{id}         - Delete request
```

---

## 🔧 Recommended Fixes

### Fix 1: Update Workflow API Service

**File:** `lib/features/workflow/data/datasources/workflow_api_service.dart`

**Changes Needed:**

```dart
// REMOVE these generic endpoints:
@GET('/api/v1/requests/my')
Future<List<Request>> getMyRequests({...});

@GET('/api/v1/requests/pending-approval')
Future<List<Request>> getPendingApprovalRequests({...});

@GET('/api/v1/requests/{id}')
Future<Request> getRequestById(@Path('id') String requestId);

@PUT('/api/v1/requests/{id}')
Future<Request> updateRequest(...);

// ADD specific endpoints:

// On-Duty Requests
@GET(ApiConstants.onDutyRequests)
Future<List<OnDutyRequest>> getMyOnDutyRequests({
  @Query('status') String? status,
});

@GET('${ApiConstants.onDutyRequests}/{id}')
Future<OnDutyRequest> getOnDutyRequestById(@Path('id') String id);

@PUT('${ApiConstants.onDutyRequests}/{id}')
Future<OnDutyRequest> updateOnDutyRequest(
  @Path('id') String id,
  @Body() Map<String, dynamic> data,
);

@DELETE('${ApiConstants.onDutyRequests}/{id}')
Future<void> deleteOnDutyRequest(@Path('id') String id);

// Leave Requests
@GET(ApiConstants.leaveRequests)
Future<List<LeaveRequest>> getMyLeaveRequests({
  @Query('status') String? status,
});

@GET('${ApiConstants.leaveRequests}/{id}')
Future<LeaveRequest> getLeaveRequestById(@Path('id') String id);

@PUT('${ApiConstants.leaveRequests}/{id}')
Future<LeaveRequest> updateLeaveRequest(
  @Path('id') String id,
  @Body() Map<String, dynamic> data,
);

@DELETE('${ApiConstants.leaveRequests}/{id}')
Future<void> deleteLeaveRequest(@Path('id') String id);
```

### Fix 2: WebSocket Authentication

**Option A: Keep current implementation (protocol-based)**
- Verify backend supports Sec-WebSocket-Protocol header
- Check token format is correct

**Option B: Use query parameter**

```dart
// In websocket_service.dart
final wsUrl = kDebugMode ? ApiConstants.wsUrlDev : ApiConstants.wsUrlProd;
final uri = Uri.parse('$wsUrl?token=$_accessToken');

_channel = WebSocketChannel.connect(uri);
```

**Option C: Hybrid approach**

```dart
// Try protocol first, fallback to query parameter
try {
  _channel = WebSocketChannel.connect(
    uri,
    protocols: ['Bearer', _accessToken!],
  );
} catch (e) {
  // Fallback to query parameter
  final uriWithToken = Uri.parse('$wsUrl?token=$_accessToken');
  _channel = WebSocketChannel.connect(uriWithToken);
}
```

### Fix 3: Upload File Screen

**Investigation Steps:**
1. Check if Scaffold body is rendering
2. Verify form fields are present
3. Check for loading states
4. Look for conditional rendering

**Possible Fix:**
- Ensure all form widgets are properly rendered
- Check if there's a loading state blocking the UI
- Verify file picker integration

---

## 🧪 Testing Plan

### Test 1: On-Duty Requests
```bash
# After fixing endpoints
1. Navigate to Requests screen
2. Should load on-duty requests
3. Should not show 404 error
4. Should display requests or empty state
```

### Test 2: Leave Requests
```bash
1. Navigate to Requests screen
2. Switch to leave requests tab
3. Should load leave requests
4. Should not show 404 error
```

### Test 3: WebSocket
```bash
1. Login to app
2. Check console for WebSocket connection
3. Should connect without 401 error
4. Should show "Connected" status
```

### Test 4: Upload File
```bash
1. Navigate to Files screen
2. Click Upload button
3. Should show upload form
4. Should have file picker button
5. Should have submit button
```

---

## 📊 Priority

| Issue | Priority | Impact | Effort |
|-------|----------|--------|--------|
| Invalid `/api/v1/requests/my` endpoint | 🔴 HIGH | Blocks requests feature | Medium |
| WebSocket 401 error | 🟡 MEDIUM | Real-time features don't work | Low-Medium |
| Upload file blank screen | 🟡 MEDIUM | Can't upload files | Low |

---

## ✅ Action Items

### Immediate (High Priority):
1. [ ] Update workflow_api_service.dart with correct endpoints
2. [ ] Run build_runner to regenerate API code
3. [ ] Update repository to use new endpoints
4. [ ] Test requests screen

### Short-term (Medium Priority):
1. [ ] Investigate WebSocket authentication
2. [ ] Test alternative WebSocket auth methods
3. [ ] Fix upload file screen rendering
4. [ ] Add error handling for missing endpoints

### Long-term (Nice to have):
1. [ ] Add unified requests interface in app layer
2. [ ] Implement request type abstraction
3. [ ] Add comprehensive error messages
4. [ ] Create fallback mechanisms

---

## 📝 Notes

### Backend Verification Needed:
- [ ] Confirm `/api/v1/on-duty` endpoint exists and works
- [ ] Confirm `/api/v1/leave-requests` endpoint exists and works
- [ ] Verify WebSocket authentication method
- [ ] Check if backend is running on localhost:8080

### App Changes Required:
- [ ] Update API service definitions
- [ ] Regenerate Retrofit code
- [ ] Update repository layer
- [ ] Update UI to handle separate request types
- [ ] Add proper error handling

---

**Status**: ⚠️ **REQUIRES FIXES**  
**Blocking**: ✅ Requests feature, WebSocket, File upload  
**Next Step**: Update API service with correct endpoints

---

**Identified By**: Cascade AI Assistant  
**Date**: 2025-09-30 01:36:00 IST  
**Severity**: HIGH (Blocks core features)
