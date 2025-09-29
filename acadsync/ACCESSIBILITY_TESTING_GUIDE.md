# ♿ Accessibility Testing Guide - AcadSync

**Last Updated**: 2025-09-30  
**Status**: Ready for Testing

---

## 🎯 Overview

This guide provides comprehensive instructions for testing the accessibility features of the AcadSync Flutter app on both Android and iOS platforms.

---

## 📱 Platform-Specific Setup

### Android - TalkBack

#### Enable TalkBack:
1. Open **Settings** → **Accessibility**
2. Select **TalkBack**
3. Toggle **Use TalkBack** to ON
4. Confirm the dialog

#### TalkBack Gestures:
- **Swipe Right**: Move to next item
- **Swipe Left**: Move to previous item
- **Double Tap**: Activate selected item
- **Swipe Down then Right**: Read from top
- **Swipe Up then Right**: Read from current position
- **Two Finger Swipe**: Scroll
- **Three Finger Swipe**: Navigate between pages

#### Quick Toggle:
- Press **Volume Up + Volume Down** for 3 seconds

---

### iOS - VoiceOver

#### Enable VoiceOver:
1. Open **Settings** → **Accessibility**
2. Select **VoiceOver**
3. Toggle **VoiceOver** to ON

#### VoiceOver Gestures:
- **Swipe Right**: Move to next item
- **Swipe Left**: Move to previous item
- **Double Tap**: Activate selected item
- **Three Finger Swipe**: Scroll
- **Two Finger Tap**: Pause/Resume speech
- **Rotor**: Rotate two fingers to change navigation mode

#### Quick Toggle:
- **Triple-click Home button** (or Side button on newer devices)
- Or use **Accessibility Shortcut** in Settings

---

## ✅ Testing Checklist

### 1. Navigation Testing

#### Bottom Navigation Bar
- [ ] All tabs are announced correctly
- [ ] Current tab is indicated
- [ ] Icons have proper labels
- [ ] Tab switching works with double tap

**Expected Announcements:**
- "Dashboard, tab, 1 of 5"
- "Files, tab, 2 of 5"
- "Notifications, tab, 3 of 5"
- "Profile, tab, 4 of 5"

#### App Bar
- [ ] Title is announced
- [ ] Back button is labeled "Navigate up" or "Back"
- [ ] Action buttons have descriptive labels
- [ ] Menu items are accessible

---

### 2. Button Testing

#### All Buttons Should:
- [ ] Have descriptive labels
- [ ] Announce "button" after label
- [ ] Provide hints for complex actions
- [ ] Have minimum 48x48 touch target
- [ ] Provide haptic feedback (optional)

**Test These Buttons:**
- Login button: "Login button. Double tap to sign in"
- Download button: "Download button. Double tap to download file"
- Upload button: "Upload button. Double tap to select file"
- Submit button: "Submit button. Double tap to submit form"

---

### 3. Form Field Testing

#### Text Fields
- [ ] Label is announced before input
- [ ] Hint text is provided
- [ ] Error messages are announced
- [ ] Keyboard type is appropriate
- [ ] Focus moves logically between fields

**Test Forms:**
- Login form (email, password)
- Registration form (all fields)
- Request creation form
- Profile editing form

**Expected Behavior:**
```
"Email, text field, required"
"Password, secure text field, required"
"Error: Please enter a valid email"
```

---

### 4. List and Card Testing

#### Lists
- [ ] Item count is announced
- [ ] Each item has descriptive label
- [ ] Swipe gestures work for navigation
- [ ] Pull-to-refresh is accessible
- [ ] Loading states are announced

**Test Lists:**
- User list (Admin)
- File list
- Notification list
- Request list
- Substitution list

**Expected Announcements:**
```
"User list, 25 items"
"John Doe, Student, Computer Science, Double tap to view details"
"Loading more items"
```

---

### 5. Image and Icon Testing

#### Images
- [ ] All images have alt text
- [ ] Decorative images are marked as such
- [ ] Profile pictures have fallback text
- [ ] Icons have descriptive labels

**Test Images:**
- Profile avatars
- File type icons
- Status icons
- Empty state illustrations

**Expected Labels:**
```
"Profile picture of John Doe"
"PDF file icon"
"Success icon"
"No notifications illustration"
```

---

### 6. Dialog and Modal Testing

#### Dialogs
- [ ] Dialog purpose is announced
- [ ] Focus moves to dialog
- [ ] All buttons are accessible
- [ ] Dismiss action is clear
- [ ] Focus returns after close

**Test Dialogs:**
- Confirmation dialogs
- Error dialogs
- Create user dialog
- Delete confirmation
- Logout confirmation

**Expected Behavior:**
```
"Delete user dialog"
"Are you sure you want to delete this user?"
"Cancel button"
"Delete button"
```

---

### 7. Loading State Testing

#### Loading Indicators
- [ ] Loading message is announced
- [ ] Progress is indicated (if applicable)
- [ ] Completion is announced
- [ ] Errors are announced clearly

**Test Scenarios:**
- Login loading
- Data fetching
- File upload progress
- File download progress

**Expected Announcements:**
```
"Loading"
"Uploading file, 50% complete"
"File uploaded successfully"
"Error: Upload failed"
```

---

### 8. Empty State Testing

#### Empty States
- [ ] State is clearly announced
- [ ] Action buttons are accessible
- [ ] Instructions are clear

**Test Empty States:**
- No notifications
- No files
- No requests
- No search results

**Expected Announcements:**
```
"No notifications. You're all caught up!"
"No files found. Tap upload button to add files"
```

---

### 9. Error State Testing

#### Error Messages
- [ ] Errors are announced immediately
- [ ] Error type is clear
- [ ] Recovery action is provided
- [ ] Retry button is accessible

**Test Error Scenarios:**
- Network error
- Authentication error
- Validation error
- Server error

**Expected Announcements:**
```
"Error: No internet connection. Double tap retry button to try again"
"Error: Invalid email or password"
```

---

### 10. Dynamic Content Testing

#### Real-time Updates
- [ ] New notifications are announced
- [ ] WebSocket updates are accessible
- [ ] Live regions work correctly
- [ ] Updates don't interrupt user

**Test Features:**
- New notification arrival
- Substitution updates
- Request status changes

**Expected Behavior:**
```
"New notification: Your request has been approved"
"Substitution updated for Period 3"
```

---

## 🔍 Common Issues to Check

### Text Contrast
- [ ] All text meets WCAG AA standards (4.5:1 ratio)
- [ ] Links are distinguishable
- [ ] Disabled states are clear

### Touch Targets
- [ ] All interactive elements are at least 48x48 dp
- [ ] Adequate spacing between targets
- [ ] No overlapping touch areas

### Text Scaling
- [ ] App works with 200% text size
- [ ] No text truncation
- [ ] Layout doesn't break
- [ ] Scrolling works properly

### Color Blindness
- [ ] Information not conveyed by color alone
- [ ] Icons supplement color coding
- [ ] Status indicators have text labels

---

## 🧪 Testing Scenarios

### Scenario 1: Complete Login Flow
1. Enable screen reader
2. Navigate to login screen
3. Listen to all announcements
4. Fill email field
5. Fill password field
6. Tap login button
7. Verify success/error announcement

**Pass Criteria:**
- All fields are announced correctly
- Error messages are clear
- Success leads to dashboard
- Focus management is logical

---

### Scenario 2: Create a Request
1. Navigate to requests screen
2. Tap create button
3. Fill all form fields
4. Submit request
5. Verify confirmation

**Pass Criteria:**
- Form fields are in logical order
- Required fields are indicated
- Validation errors are announced
- Success message is clear

---

### Scenario 3: Browse and Download File
1. Navigate to files screen
2. Browse file list
3. Select a file
4. Download file
5. Verify download progress
6. Open downloaded file

**Pass Criteria:**
- File list is navigable
- File details are announced
- Download progress is indicated
- Completion is announced

---

### Scenario 4: View Notifications
1. Navigate to notifications tab
2. Browse notification list
3. Tap a notification
4. Navigate to related content
5. Return to notifications

**Pass Criteria:**
- Notification count is announced
- Each notification is descriptive
- Actions are clear
- Navigation is logical

---

## 📊 Testing Report Template

```markdown
## Accessibility Test Report

**Date**: [Date]
**Tester**: [Name]
**Platform**: [Android/iOS]
**Device**: [Device Model]
**Screen Reader**: [TalkBack/VoiceOver]

### Test Results

#### Navigation (Pass/Fail)
- Bottom Navigation: [ ]
- App Bar: [ ]
- Drawer: [ ]

#### Forms (Pass/Fail)
- Login: [ ]
- Registration: [ ]
- Request Creation: [ ]

#### Lists (Pass/Fail)
- User List: [ ]
- File List: [ ]
- Notification List: [ ]

#### Dialogs (Pass/Fail)
- Confirmation: [ ]
- Error: [ ]
- Info: [ ]

### Issues Found

1. [Issue Description]
   - Severity: High/Medium/Low
   - Location: [Screen/Component]
   - Expected: [Expected behavior]
   - Actual: [Actual behavior]

### Recommendations

1. [Recommendation]
2. [Recommendation]

### Overall Score

- Excellent (90-100%)
- Good (70-89%)
- Fair (50-69%)
- Poor (<50%)
```

---

## 🛠️ Tools and Resources

### Testing Tools
- **Android**: TalkBack, Accessibility Scanner
- **iOS**: VoiceOver, Accessibility Inspector
- **Web**: axe DevTools, WAVE

### Useful Commands

#### Flutter
```bash
# Run with semantics debugging
flutter run --enable-software-rendering

# Analyze accessibility
flutter analyze
```

#### Android ADB
```bash
# Enable TalkBack via ADB
adb shell settings put secure enabled_accessibility_services com.google.android.marvin.talkback/.TalkBackService

# Disable TalkBack
adb shell settings put secure enabled_accessibility_services ""
```

---

## 📚 Resources

### Guidelines
- [WCAG 2.1 Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)
- [Material Design Accessibility](https://material.io/design/usability/accessibility.html)
- [Flutter Accessibility](https://docs.flutter.dev/development/accessibility-and-localization/accessibility)

### Best Practices
- Use semantic widgets
- Provide text alternatives
- Ensure sufficient contrast
- Support text scaling
- Implement focus management
- Test with real users

---

## ✅ Sign-off Checklist

Before releasing:
- [ ] All critical flows tested with screen reader
- [ ] No blocking accessibility issues
- [ ] Text contrast meets WCAG AA
- [ ] Touch targets are adequate
- [ ] Text scaling works up to 200%
- [ ] Focus management is logical
- [ ] Error messages are clear
- [ ] Loading states are announced
- [ ] Documentation is complete
- [ ] Team trained on accessibility

---

**Status**: Ready for Testing  
**Next Review**: Before Production Release
