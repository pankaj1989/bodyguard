# Bodyguard App Suite - Full Audit Report

**Date:** 2026-03-08
**Scope:** `bodyguard/` (User App) + `bodyguard_protector/` (Protector App)
**Platform:** Flutter (Android + iOS)

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Working Features](#2-working-features)
3. [Security Issues](#3-security-issues)
4. [Bugs](#4-bugs)
5. [Summary](#5-summary)

---

## 1. Project Overview

Two Flutter apps forming a safety/emergency alert system:

- **Bodyguard (User App):** Users set check-in reminders. When an alarm fires, they respond "I'm OK" or "I need help." If they need help, emergency contacts are notified with GPS location.
- **Bodyguard Protector:** Emergency contacts receive alerts, view the user's location on a map, and respond "Can Help" / "Cannot Help."

**Tech Stack:** Flutter 3.x, Firebase Firestore, Firebase Cloud Messaging, Provider, SharedPreferences, Alarm package, Geolocator, CallKit.

**Firebase Collections:** `users`, `protector`, `groups`, `all_notification`, `notifications`

---

## 2. Working Features

### 2.1 Bodyguard (User App)

| # | Feature | Screen | Status |
|---|---------|--------|--------|
| 1 | **Splash Screen** | `main.dart` | App branding with 3-second delay, auto-navigates to Login or Home based on saved login state |
| 2 | **User Registration** | `register_screen.dart` | Name, email, phone, password, country code, language selection. Validates inputs, checks duplicate email/phone in Firestore, stores user |
| 3 | **User Login** | `login_screen.dart` | Email or phone + password authentication against Firestore. Saves session to SharedPreferences |
| 4 | **Forgot Password** | `forgot_password.dart` | Retrieves password by phone number (functional but insecure -- see SEC-03) |
| 5 | **Home Screen / Are You OK?** | `home_screen.dart` | Central hub showing "Are you ok?" with Like/Unlike buttons. Listens for alarm ring stream. Shows upcoming notifications |
| 6 | **Alarm Response (Positive)** | `home_screen.dart` | Tapping "Like" records `fired=2` in Firestore (user is safe) |
| 7 | **Alarm Response (Negative/Emergency)** | `home_screen.dart` | Tapping "Unlike" records `fired=3`, sends push notification with GPS location to all protectors via FCM |
| 8 | **Stop Alarm** | `home_screen.dart` | "Stop" button appears when alarm is ringing; stops the native alarm |
| 9 | **Scheduled Notifications** | `notification_screen.dart` | Time picker + optional date range. Creates recurring daily reminders in Firestore and schedules native alarms |
| 10 | **Quick Notifications** | `quick_notification_screen.dart` | Preset durations (5/10/20/30 min, 1 hour) or custom time via draggable number picker |
| 11 | **Upcoming Notifications** | `upcoming_notificatons_screen.dart` | Lists all pending notifications with toggle switches to enable/disable. "Activate All" / "Deactivate All" buttons |
| 12 | **Emergency Contacts** | `emergency_contact_screen.dart` | Pick contacts from device phonebook, display group ID, list/delete contacts. Stores in Firestore `groups` collection |
| 13 | **Account Settings** | `account_settings_screen.dart` | Update name, email, phone, country code, language. Syncs to Firestore and SharedPreferences |
| 14 | **Language Toggle** | `account_settings_screen.dart` | English/Danish locale switching via Provider (LanguageChangeNotifier) |
| 15 | **Alarm Vibration Toggle** | `drawer_widget.dart` | Enable/disable vibration on alarms, persisted in SharedPreferences |
| 16 | **Share App** | `drawer_widget.dart` | Share user app and protector app links via share_plus |
| 17 | **Feedback** | `drawer_widget.dart` | Opens email client for feedback |
| 18 | **Logout** | `drawer_widget.dart` | Confirmation dialog, clears SharedPreferences, stops all alarms |
| 19 | **Navigation Drawer** | `drawer_widget.dart` | Side menu with links to all screens |
| 20 | **GPS Location Capture** | `home_screen.dart` | Captures current position and attaches lat/lng to emergency notifications |

### 2.2 Bodyguard Protector App

| # | Feature | Screen | Status |
|---|---------|--------|--------|
| 1 | **Splash Screen** | `main.dart` | App branding animation, auto-login check, Firebase + CallKit initialization |
| 2 | **User Registration** | `register_screen.dart` | Same fields as user app. Stores in `protector` Firestore collection |
| 3 | **User Login** | `login_screen.dart` | Email/phone + password authentication against Firestore `protector` collection |
| 4 | **Forgot Password** | `forgot_password.dart` | Retrieves password by phone (functional but insecure) |
| 5 | **Home Screen** | `home_screen.dart` | Dashboard with 3 options: Notifications, Groups, Account Settings. Shows user name. Logout dialog |
| 6 | **Group List** | `group_list_screen.dart` | Shows groups where this protector was added as emergency contact. Tap opens dialog with "Group Members" and "Notifications" |
| 7 | **Group Members** | `group_member_screen.dart` | Lists all members in a selected group with name and phone |
| 8 | **Notification List** | `notification_list_screen.dart` | Lists notifications for groups. Distinguishes "need help" (fired=3) from protector responses. Tap navigates to detail |
| 9 | **Ask Help / Emergency Detail** | `ask_help_screen.dart` | Shows emergency details, "Open Location on Map" link, lists protector responses, "Can Help" / "Cannot Help" buttons |
| 10 | **Push Notification Handling** | `main.dart` | Receives FCM push notifications. Shows CallKit incoming call UI for emergency alerts |
| 11 | **Account Settings** | `account_settings_screen.dart` | Update profile, change language |
| 12 | **Localization** | Throughout | English/Danish support via ARB files |

### 2.3 Common / Shared Components

| Component | File | Description |
|-----------|------|-------------|
| ButtonWidget | `common/button_widget.dart` | Reusable styled ElevatedButton |
| GradientBackgroundWidget | `common/gradient_background_widget.dart` | Red/mauve gradient background with SafeArea |
| WhiteBoxTextField | `common/whitebox_textfield.dart` | Styled text input with white border |
| FadeInImageWidget | `common/fade_in_image_widget.dart` | Delayed image display (fade not actually working -- see BUG-25) |
| NumberSelection | `common/number_selection.dart` | Draggable number stepper with spring animation |
| SharedPrefs | `utils/prefs.dart` | Singleton SharedPreferences wrapper |
| LanguageChangeNotifier | `utils/languageChangeNotifier.dart` | Provider-based locale management |
| Firebase Functions | `utils/firebase_functions.dart` | All Firestore CRUD operations |
| Notification Model | `utils/notification_model.dart` | Data model with fired/id/timestamp/type |
| GroupContact Model | `utils/group_contact_model.dart` | Data model with name/phone/userId/groupName |

---

## 3. Security Issues

### CRITICAL

#### SEC-01: Hardcoded Firebase Credentials in Source Code
- **Files:**
  - `bodyguard/lib/main.dart` lines 26-29
  - `bodyguard_protector/lib/main.dart` lines 86-90
- **Code:**
  ```dart
  apiKey: "AIzaSyBY0Yq-7tlUZaQYb_YCtuxiHVwFJMVB_aY",
  appId: "1:371983264670:android:178f0a97a36bb1817e048f",
  messagingSenderId: "371983264670",
  projectId: "bodyguard-c588e",
  ```
- **Risk:** Anyone with access to the source code can access the Firebase project. API keys committed to version control can be scraped.
- **Fix:** Use `flutterfire configure` to generate `firebase_options.dart`, add to `.gitignore`. Or load from environment variables.

#### SEC-02: Passwords Stored as Plain Text in Firestore
- **Files:**
  - `bodyguard/lib/utils/firebase_functions.dart` line 31
  - `bodyguard_protector/lib/utils/firebase_functions.dart` line 28
- **Code:**
  ```dart
  'password': password,
  ```
- **Risk:** If the database is breached, every user's password is immediately exposed. Violates basic security principles.
- **Fix:** Hash passwords with bcrypt/argon2 before storing. Better yet, migrate to Firebase Authentication entirely.

#### SEC-03: Forgot Password Reveals Plain Text Password
- **Files:**
  - `bodyguard/lib/sidebar/forgot_password.dart` lines 130-151
  - `bodyguard_protector/lib/auth/forgot_password.dart` lines 132-153
- **Code:**
  ```dart
  String fetch = await getPassword(selectCode, phoneController.text.toString().trim());
  // ...
  content: Text('Your password is $fetch'),
  ```
- **Risk:** Anyone with a phone number can retrieve the account's password. Combined with SEC-02, this is catastrophic.
- **Fix:** Implement a proper password reset flow (email/SMS verification + reset link). Never display passwords.

#### SEC-04: Custom Auth System Instead of Firebase Auth
- **Files:** `firebase_functions.dart` in both apps (presentCredentials function)
- **Code:**
  ```dart
  .where('password', isEqualTo: password).get();
  ```
- **Risk:** No rate limiting, no account lockout, no secure token management, no OAuth support. Passwords traverse the network as plain text Firestore queries. Brute-force attacks are trivial.
- **Fix:** Migrate to Firebase Authentication which provides all of these protections out of the box.

#### SEC-05: No Firestore Security Rules
- **Files:** No `firestore.rules` file found in either project
- **Risk:** Without properly configured security rules, any authenticated (or anonymous) client can read/write any collection. Users can read other users' passwords, notifications, and location data.
- **Fix:** Implement strict Firestore Security Rules. Move sensitive operations to Cloud Functions.

### HIGH

#### SEC-06: Push Notification Endpoint Has No Authentication
- **Files:**
  - `bodyguard/lib/sidebar/home_screen.dart` line 315
  - `bodyguard_protector/lib/auth/ask_help_screen.dart` line 304
- **Code:**
  ```dart
  Response response = await dio.post(
    'https://topofstores.com/notification/push_notification.php',
    data: {'token': element, 'call': call}
  );
  ```
- **Risk:** No API key, no auth header, no CSRF protection. Anyone who discovers this URL can send push notifications to any device token. Enables notification spam and phishing.
- **Fix:** Add authentication to the endpoint. Use Firebase Cloud Functions or FCM Admin SDK from a secured backend.

#### SEC-07: Cleartext Traffic Enabled (User App)
- **File:** `bodyguard/android/app/src/main/AndroidManifest.xml` line 21
- **Code:**
  ```xml
  android:usesCleartextTraffic="true"
  ```
- **Risk:** Allows unencrypted HTTP traffic, enabling man-in-the-middle attacks.
- **Fix:** Set to `false`. Ensure all endpoints use HTTPS.

#### SEC-08: Hardcoded CallKit API Key (Protector App)
- **File:** `bodyguard_protector/lib/main.dart` line 51
- **Code:**
  ```dart
  headers: <String, dynamic>{'apiKey': 'Abc@123!', 'platform': 'flutter'},
  ```
- **Risk:** API key exposed in source code.
- **Fix:** Move to environment variables or secure config.

#### SEC-09: FCM Tokens Logged to Console
- **Files:**
  - `bodyguard/lib/utils/firebase_functions.dart` line 97
  - `bodyguard_protector/lib/main.dart` line 334
  - `bodyguard_protector/lib/utils/firebase_functions.dart` line 82
- **Code:**
  ```dart
  print('FCM Token: $token');
  print('Device Token FCM: $token');
  ```
- **Risk:** FCM tokens enable sending push notifications to specific devices. Leaked tokens allow notification spam.
- **Fix:** Remove all print statements or guard with `kDebugMode`.

### MEDIUM

#### SEC-10: Sensitive Data Logged Throughout Codebase
- **Files:** Throughout both apps -- dozens of `print()` calls
- **Risk:** User names, phone numbers, email addresses, tokens, and internal data structures appear in device logs, readable on rooted/jailbroken devices or during debugging.
- **Fix:** Remove all `print()` statements in production. Use a logging framework with levels.

#### SEC-11: User Data Stored in SharedPreferences Unencrypted
- **Files:** `utils/prefs.dart` in both apps
- **Risk:** Name, email, phone, userId, token stored as plain text XML/plist on device. Readable on rooted/jailbroken devices.
- **Fix:** Use `flutter_secure_storage` for sensitive data.

#### SEC-12: No Input Sanitization for Firestore Operations
- **Files:** `firebase_functions.dart` in both apps
- **Risk:** User inputs stored directly without sanitization. While Firestore resists SQL injection, XSS payloads stored in data could be rendered if a web version is added.
- **Fix:** Sanitize and validate all inputs before storing.

#### SEC-13: Location Data Accessible Without Authorization
- **Files:** `firebase_functions.dart` -- notification queries
- **Risk:** Any protector reading notifications can see exact GPS coordinates. No access control verifies the protector belongs to that group.
- **Fix:** Enforce group membership checks. Use Firestore Security Rules to restrict location access.

#### SEC-14: No HTTPS Certificate Pinning
- **Files:** HTTP calls in both apps
- **Risk:** Without certificate pinning, MITM attacks with forged certificates can intercept API traffic.
- **Fix:** Implement certificate pinning for all API endpoints.

### LOW

#### SEC-15: No Password Strength Requirements
- **Files:** `register_screen.dart` in both apps
- **Risk:** Registration only checks password is non-empty. Users can set "1" as their password.
- **Fix:** Require minimum 8 characters, mixed case, numbers, and special characters.

#### SEC-16: No Rate Limiting on Login Attempts
- **Files:** `login_screen.dart` in both apps
- **Risk:** Unlimited brute-force attempts possible.
- **Fix:** Implement client-side throttling and server-side rate limiting.

#### SEC-17: Placeholder Feedback Email
- **File:** `bodyguard/lib/sidebar/drawer_widget.dart` line 422
- **Code:**
  ```dart
  path: 'hello@gmail.com',
  ```
- **Risk:** User feedback goes to a random/placeholder Gmail address.
- **Fix:** Replace with actual company support email.

---

## 4. Bugs

### CRITICAL BUGS

#### BUG-01: `findCurrentLocation()` Called Inside `build()` -- Infinite Rebuild Loop
- **File:** `bodyguard/lib/sidebar/home_screen.dart` line 53
- **Code:**
  ```dart
  Widget build(BuildContext context) {
      findCurrentLocation(context);
  ```
- **Problem:** `findCurrentLocation()` is async and calls `setState()`. Calling it inside `build()` creates an infinite loop: `build -> findCurrentLocation -> setState -> build -> ...`. This causes severe performance issues, excessive GPS polling, battery drain, and potential app freezing.
- **Fix:** Move to `initState()` or guard with a flag to call only once.

#### BUG-02: ALL Notifications Visible to ALL Users -- Missing userId Filter
- **File:** `bodyguard/lib/utils/firebase_functions.dart` lines 247-268
- **Code:**
  ```dart
  await FirebaseFirestore.instance
      .collection('all_notification')
      .where('fired', whereIn: [0, 4])
      .get();
  ```
- **Problem:** The `upcomingNotificationList` query does not filter by `userId`. Every user sees every other user's notifications. Same issue in:
  - `getReminderList()` (line 203) -- sets alarms for ALL users' reminders
  - `checkAlarmAlreadyPlayed()` (line 270) -- returns first notification with `fired==0` from ANY user
- **Fix:** Add `.where('userId', isEqualTo: SharedPrefs().getValue(PrefKey.userId))` to all queries.

#### BUG-03: Login Logic Checks Wrong Field for Phone Number
- **Files:**
  - `bodyguard/lib/auth/login_screen.dart` line 228
  - `bodyguard_protector/lib/auth/login_screen.dart` line 226
- **Code:**
  ```dart
  if (containsNumber(password.text.toString().trim())) {
  ```
- **Problem:** Checks if the **password** field contains a number to decide if the user entered a phone number. Should check `emailPhone` field. If a user enters an email with no digits but has digits in their password, the wrong authentication path is triggered.
- **Fix:** Change to `containsNumber(emailPhone.text.toString().trim())`.

#### BUG-04: Inverted `mounted` Check Shows Loader on Disposed Widget
- **File:** `bodyguard/lib/sidebar/home_screen.dart` lines 451-453
- **Code:**
  ```dart
  if(!mounted) {
    showLoader(context);
  }
  ```
- **Problem:** Logic is inverted. Shows loader when widget is NOT mounted, which crashes because `context` is invalid after disposal.
- **Fix:** Change to `if(mounted)`.

#### BUG-05: Nested `MaterialApp` Widgets Break Navigation
- **Files (User App):**
  - `bodyguard/lib/sidebar/home_screen.dart` line 54
  - `bodyguard/lib/sidebar/account_settings_screen.dart` line 52
  - `bodyguard/lib/sidebar/notification_screen.dart` line 39
  - `bodyguard/lib/sidebar/quick_notification_screen.dart` line 49
  - `bodyguard/lib/sidebar/upcoming_notificatons_screen.dart` line 21
  - `bodyguard/lib/sidebar/forgot_password.dart` line 42
- **Files (Protector App):**
  - `bodyguard_protector/lib/auth/forgot_password.dart` line 44
  - `bodyguard_protector/lib/auth/account_settings_screen.dart` line 54
- **Problem:** Screens return `MaterialApp(home: Scaffold(...))` instead of just `Scaffold(...)`. This creates nested navigators, breaking `Navigator.pop()`, losing localization context, and causing the back button to show a black screen.
- **Fix:** Replace `MaterialApp(home: Scaffold(...))` with just `Scaffold(...)` in all screens.

#### BUG-06: `visibilityHelpButton()` Always Returns `true`
- **File:** `bodyguard_protector/lib/auth/ask_help_screen.dart` lines 279-286
- **Code:**
  ```dart
  bool visibilityHelpButton() {
      if (widget.notificationModel.fired == 10) {
        return true;
      } else if (widget.notificationModel.fired == 11) {
        return true;
      }
      return true;
  }
  ```
- **Problem:** All branches return `true`. The "Can Help" / "Cannot Help" buttons are always visible even after the protector has already responded. This allows duplicate responses.
- **Fix:** Return `false` for fired values 10 and 11 (already responded).

### HIGH BUGS

#### BUG-07: `NotificationModel.fromMap()` Uses Wrong Default Types
- **Files:**
  - `bodyguard/lib/utils/notification_model.dart` line 14
  - `bodyguard_protector/lib/utils/notification_model.dart` lines 33-46
- **Code:**
  ```dart
  fired: map['fired'] ?? '',  // int field defaulting to String ''
  id: map['id'] ?? '',        // int field defaulting to String ''
  timestamp: map['timestamp'] ?? '',  // Timestamp defaulting to String ''
  ```
- **Problem:** If any field is null in Firestore, the empty string `''` default causes a runtime type error crash.
- **Fix:** Use proper defaults: `fired: map['fired'] ?? 0`, `id: map['id'] ?? 0`, `timestamp: map['timestamp'] ?? Timestamp.now()`.

#### BUG-08: Same Alarm ID Used for All Date Range Entries
- **File:** `bodyguard/lib/utils/firebase_functions.dart` lines 144-163
- **Code:**
  ```dart
  for (var element in days) {
    dateTime = convertStringDateToDateTime(element, selectTime);
    var data = {'timestamp': dateTime, 'id': generateId, ...};
  ```
- **Problem:** When a date range is selected, every day gets the same alarm `id`. `Alarm.set` overwrites previous alarms with the same ID, so only the last day's alarm actually fires.
- **Fix:** Generate a unique ID per day entry.

#### BUG-09: `addContactFirebase` Parameter Shadowing
- **File:** `bodyguard/lib/utils/firebase_functions.dart` lines 283-284
- **Code:**
  ```dart
  Future<void> addContactFirebase(List<GroupContactModel> contact, String userId) async {
    String userId = SharedPrefs().getValue(PrefKey.userId);
  ```
- **Problem:** The `userId` parameter is immediately shadowed by a local variable. The parameter is never used.
- **Fix:** Remove the parameter or remove the local variable.

#### BUG-10: `endCurrentCall()` Force-Unwraps Potentially Null UUID
- **File:** `bodyguard_protector/lib/main.dart` lines 210-213
- **Code:**
  ```dart
  Future<void> endCurrentCall() async {
      initCurrentCall();  // NOT awaited
      await FlutterCallkitIncoming.endCall(_currentUuid!);
  }
  ```
- **Problem:** `initCurrentCall()` is async but not awaited. `_currentUuid` may still be null when force-unwrapped with `!`, causing a null assertion crash.
- **Fix:** Add `await` before `initCurrentCall()`.

#### BUG-11: Race Condition Between Splash Timer and Firebase Init
- **File:** `bodyguard_protector/lib/main.dart` lines 168-185
- **Problem:** `initFirebase()` is async but not awaited. The 2-second timer fires and navigates regardless of whether Firebase is ready. If Firebase init takes longer than 2 seconds, the app navigates to screens that depend on Firebase, causing crashes.
- **Fix:** Await `initFirebase()` before starting the navigation timer.

#### BUG-12: `CountryList.countries` Contains Duplicate Values
- **File:** `bodyguard_protector/lib/auth/register_screen.dart` -- CountryList class
- **Problem:** Duplicate entries: `+1` appears twice, `+1809` twice, `+7` four times. `DropdownButton` requires unique values and will crash with an assertion error.
- **Fix:** Remove duplicates from the country code list.

#### BUG-13: `getMembersToken()` Only Strips `+91` and `+45` Country Codes
- **File:** `bodyguard_protector/lib/utils/firebase_functions.dart` lines 419-420
- **Code:**
  ```dart
  String normalizedPhone = phone.replaceAll(RegExp(r'^\+91|^0'), '');
  String number = normalizedPhone.replaceAll(RegExp(r'^\+45'), '');
  ```
- **Problem:** Only Indian and Danish country codes are stripped. Users from other countries will never be matched, so their protectors won't receive notifications.
- **Fix:** Strip all country codes dynamically or store phone numbers in a normalized format.

#### BUG-14: `getGroupsWhichAddedEmergency` Uses Fragile 8-Digit Substring Matching
- **File:** `bodyguard_protector/lib/utils/firebase_functions.dart` line 365
- **Code:**
  ```dart
  String number = phone.length > 8 ? phone.substring(phone.length - 8) : phone;
  ```
- **Problem:** Takes only the last 8 digits to match. Different users from different countries could share the same last 8 digits, causing false matches.
- **Fix:** Store and match full normalized phone numbers.

#### BUG-15: `NumberSelection` Widget Only Handles Horizontal Drag
- **File:** `bodyguard/lib/common/number_selection.dart` lines 199-202
- **Code:**
  ```dart
  onHorizontalDragStart: _onPanStart,
  onHorizontalDragUpdate: _onPanUpdate,
  onHorizontalDragEnd: _onPanEnd,
  ```
- **Problem:** The widget supports `Axis.vertical` direction but only listens for horizontal drags. In `quick_notification_screen.dart` line 165 it's used with `direction: Axis.vertical`, so dragging vertically does nothing.
- **Fix:** Add vertical drag handlers or switch based on the `direction` property.

### MEDIUM BUGS

#### BUG-16: Missing `await` on Firebase Operations
- **Files:**
  - `bodyguard/lib/sidebar/quick_notification_screen.dart` lines 234, 237, 240, 243, 246 -- `addQuickNotificationFirebase()` not awaited
  - `bodyguard/lib/sidebar/account_settings_screen.dart` line 228 -- `updateUserToFirestore()` not awaited
  - `bodyguard/lib/sidebar/emergency_contact_screen.dart` line 85 -- `addContactFirebase()` not awaited
  - `bodyguard_protector/lib/auth/account_settings_screen.dart` line 230 -- `updateUserToFirestore()` not awaited
- **Problem:** Success toasts shown before Firebase operations complete. If operations fail, user thinks it succeeded.
- **Fix:** Add `await` to all async Firebase calls.

#### BUG-17: `dispose()` Called in Wrong Order
- **Files:**
  - `bodyguard/lib/auth/register_screen.dart` lines 302-306
  - `bodyguard/lib/sidebar/emergency_contact_screen.dart` lines 241-245
  - `bodyguard/lib/sidebar/notification_screen.dart` lines 178-182
  - `bodyguard_protector/lib/auth/register_screen.dart` lines 342-346
- **Code:**
  ```dart
  void dispose() {
      super.dispose();    // Called first -- BAD
      dismissLoader();    // Context is invalid after super.dispose()
  }
  ```
- **Problem:** `super.dispose()` should be last. After it's called, `context` is invalid and `dismissLoader()` can crash.
- **Fix:** Call `super.dispose()` as the last statement.

#### BUG-18: Alarm Stream Listener Never Cancelled
- **File:** `bodyguard/lib/sidebar/home_screen.dart` lines 436-448
- **Problem:** `Alarm.ringStream.stream.listen()` returns a `StreamSubscription` that is never stored or cancelled in `dispose()`. Navigating away and back creates duplicate listeners.
- **Fix:** Store the subscription and cancel it in `dispose()`.

#### BUG-19: `TextEditingController` Instances Never Disposed
- **Files:** `login_screen.dart`, `register_screen.dart`, `account_settings_screen.dart`, `forgot_password.dart` in both apps
- **Problem:** Controllers are created but never disposed, causing memory leaks.
- **Fix:** Dispose all TextEditingControllers in `dispose()`.

#### BUG-20: `initLocal()` Called Inside `build()` on Every Rebuild
- **Files:**
  - `bodyguard/lib/main.dart` line 61
  - `bodyguard_protector/lib/main.dart` line 123
- **Problem:** `initLocal()` is called every `build()`, resetting locale on every rebuild. If it triggers `notifyListeners()`, this causes an infinite loop.
- **Fix:** Call once during initialization, not in `build()`.

#### BUG-21: `SharedPrefs().init()` Called Redundantly in Every Screen
- **Files:** Every screen's `initState()` in both apps
- **Problem:** Already initialized in `main()`. Redundant async `init()` calls in `initState()` are not awaited, creating race conditions where `getValue()` may read stale data.
- **Fix:** Remove all redundant `SharedPrefs().init()` calls from initState.

#### BUG-22: `UpcomingNotificationsScreen` Has Mutable State on Widget Class
- **File:** `bodyguard/lib/sidebar/upcoming_notificatons_screen.dart` line 10
- **Code:**
  ```dart
  class UpcomingNotificationsScreen extends StatefulWidget {
    List<NotificationModel> notificationList = [];
  ```
- **Problem:** Mutable field on `StatefulWidget`. Flutter can reuse widget instances, leading to stale state.
- **Fix:** Move to State class or make `final`.

#### BUG-23: `DropdownButton` Crash When Stored Value Not in Items List
- **Files:**
  - `bodyguard/lib/sidebar/account_settings_screen.dart` line 41 (`selectCode`)
  - `bodyguard/lib/sidebar/account_settings_screen.dart` line 42 (`selectLanguage`)
  - `bodyguard_protector/lib/auth/account_settings_screen.dart` lines 43-44
  - `bodyguard_protector/lib/auth/forgot_password.dart` line 33
- **Problem:** Values loaded from SharedPreferences may not match any item in the dropdown list (empty string, different format). This causes Flutter assertion error: "There should be exactly one item with [DropdownButton]'s value."
- **Fix:** Validate stored values against dropdown items. Provide fallback defaults.

#### BUG-24: Quick Notification Shows Success Toast Even on Invalid Selection
- **File:** `bodyguard/lib/sidebar/quick_notification_screen.dart` lines 250-254
- **Problem:** When user selects "Select" (placeholder), a negative toast fires but then the success toast `positiveMessageToast('Set reminder success')` fires unconditionally right after.
- **Fix:** Return early from invalid selections or move success toast inside valid branches.

#### BUG-25: `FadeInImageWidget` Does Not Actually Fade
- **Files:**
  - `bodyguard/lib/common/fade_in_image_widget.dart`
  - `bodyguard_protector/lib/common/fade_in_image_widget.dart`
- **Code:**
  ```dart
  opacity: const AlwaysStoppedAnimation(1.0),
  ```
- **Problem:** The `FadeTransition` uses `AlwaysStoppedAnimation(1.0)` -- always fully opaque. No actual fade animation occurs.
- **Fix:** Use an `AnimationController` with a tween from 0.0 to 1.0.

#### BUG-26: `generateTimestampId()` Is Collision-Prone
- **File:** `bodyguard/lib/utils/reminders.dart` lines 110-123
- **Code:**
  ```dart
  int combinedValue = (timestamp * 100000 + random) % 100000;
  ```
- **Problem:** Reduces to 5 digits (0-99999). With multiple users, ID collisions are highly likely. `int.tryParse(uniqueId) ?? 0` can return `0`, which conflicts with alarm ID checks.
- **Fix:** Use UUID or a larger ID space.

#### BUG-27: `Google.navigation` URI Scheme May Not Work
- **File:** `bodyguard_protector/lib/auth/ask_help_screen.dart` lines 259-273
- **Code:**
  ```dart
  final uri = Uri(scheme: "google.navigation", queryParameters: {'q': '$lat, $lng'});
  ```
- **Problem:** `google.navigation` is not a universal URI scheme. On many devices `canLaunchUrl` returns false. Location never opens.
- **Fix:** Use `https://www.google.com/maps/search/?api=1&query=$lat,$lng`.

#### BUG-28: No Error Handling on Firebase Operations
- **Files:** `firebase_functions.dart` in both apps (throughout)
- **Problem:** No try-catch blocks on any Firebase operation. Network errors, missing documents, or permission errors cause unhandled exceptions and app crashes.
- **Fix:** Wrap all Firebase operations in try-catch blocks.

### LOW BUGS

#### BUG-29: Privacy Policy Link Does Nothing
- **File:** `bodyguard/lib/sidebar/drawer_widget.dart` line 315
- **Code:**
  ```dart
  onTap: () {},
  ```
- **Problem:** Empty handler. Privacy policy screen is not implemented.
- **Fix:** Implement privacy policy screen or link to a URL.

#### BUG-30: `debugPrint(e)` Expects String but Gets Exception
- **File:** `bodyguard/lib/sidebar/home_screen.dart` line 469
- **Code:**
  ```dart
  }).catchError((e) {
      debugPrint(e);
  });
  ```
- **Problem:** `debugPrint` expects `String?`. An `Exception` object causes a type error.
- **Fix:** Change to `debugPrint(e.toString())`.

#### BUG-31: `SplashScreen` Timer May Fire After Widget Disposal
- **Files:**
  - `bodyguard/lib/main.dart` lines 102-114
  - `bodyguard_protector/lib/main.dart` lines 168-185
- **Problem:** Timer fires after 2-3 seconds and uses `context` for navigation. If widget is disposed before timer fires, `context` is invalid.
- **Fix:** Check `mounted` before navigating, or cancel timer in `dispose()`.

#### BUG-32: `BodyguardApp` StatelessWidget Has Non-Final Field
- **File:** `bodyguard/lib/main.dart` line 54
- **Code:**
  ```dart
  class BodyguardApp extends StatelessWidget {
    String locale = 'en';
  ```
- **Problem:** `StatelessWidget` should be immutable. Non-final field violates the contract.
- **Fix:** Make `locale` final or convert to `StatefulWidget`.

#### BUG-33: Missing Language Dropdown Validation on Registration
- **File:** `bodyguard/lib/auth/register_screen.dart` lines 264-279
- **Problem:** User can register with "Select Language" as their language. No validation checks this.
- **Fix:** Validate that a real language is selected.

#### BUG-34: `updateUserToFirestore` Defined Twice (Protector App)
- **File:** `bodyguard_protector/lib/auth/account_settings_screen.dart` lines 251-264 AND `bodyguard_protector/lib/utils/firebase_functions.dart` lines 54-67
- **Problem:** Same function defined in two files. The one in account_settings_screen shadows the utility one.
- **Fix:** Remove the duplicate and import from `firebase_functions.dart`.

#### BUG-35: Typo in Android Package Name (Protector App)
- **File:** `bodyguard_protector/android/app/build.gradle` lines 27, 46
- **Code:**
  ```groovy
  namespace "com.bodygouard.protector.bodyguard_protector"
  applicationId "com.bodygouard.protector.bodyguard_protector"
  ```
- **Problem:** "bodygouard" is a typo for "bodyguard". The app installs with a misspelled package name.
- **Fix:** Correct to `com.bodyguard.protector.bodyguard_protector`.

#### BUG-36: `GroupContactModel.fromMap()` Missing Null-Safe Defaults (Protector App)
- **File:** `bodyguard_protector/lib/utils/group_contact_model.dart` lines 25-26
- **Code:**
  ```dart
  appUserName: map['app_user_name'],
  appUserNumber: map['app_user_number']
  ```
- **Problem:** These required `String` fields have no `?? ''` fallback. If Firestore document is missing these fields, a null is assigned to a non-nullable String, causing a runtime crash.
- **Fix:** Add `?? ''` fallback.

#### BUG-37: `ExpandableButtonList` Switches Are Non-Functional
- **Files:**
  - `bodyguard/lib/common/expandable_button_widget.dart`
  - `bodyguard_protector/lib/common/expandable_button_widget.dart`
- **Problem:** Switch values hardcoded to `true`, `onChanged` callbacks are empty.
- **Fix:** Connect to actual state or remove unused widget.

#### BUG-38: `WhiteBoxTextField` Creates New Controller on Every Rebuild
- **File:** `bodyguard_protector/lib/common/whitebox_textfield.dart` line 17
- **Code:**
  ```dart
  controller: controller ?? TextEditingController(),
  ```
- **Problem:** When no controller is passed, a new one is created each rebuild, losing text content. The orphaned controller is never disposed.
- **Fix:** Always require a controller or create one in a stateful wrapper.

#### BUG-39: `isValidPhoneNumber` Regex Too Permissive
- **Files:** `utils/utils.dart` in both apps
- **Code:**
  ```dart
  r'^\+?[0-9-]+$'
  ```
- **Problem:** Accepts `---`, `+`, or `0-0` as valid phone numbers.
- **Fix:** Require minimum digit count: `r'^\+?[\d]{7,15}$'`.

#### BUG-40: No Login Field Empty Validation
- **Files:** `login_screen.dart` in both apps
- **Problem:** Pressing Login with empty fields triggers Firebase calls instead of showing an error message.
- **Fix:** Add empty field validation before Firebase calls.

---

## 5. Summary

| Category | Count | Breakdown |
|----------|-------|-----------|
| **Working Features** | **32** | 20 in User App, 12 in Protector App |
| **Security Issues** | **17** | 5 Critical, 4 High, 5 Medium, 3 Low |
| **Bugs** | **40** | 6 Critical, 9 High, 13 Medium, 12 Low |

### Top Priority Fixes

| Priority | Issue | Impact |
|----------|-------|--------|
| 1 | SEC-02 + SEC-03 + SEC-04: Replace custom auth with Firebase Authentication | Eliminates plain text passwords, password display, and missing rate limiting |
| 2 | BUG-02: Add userId filter to ALL notification queries | Prevents cross-user data leakage |
| 3 | BUG-01: Move `findCurrentLocation()` out of `build()` | Stops infinite rebuild loop / app freeze |
| 4 | SEC-05: Implement Firestore Security Rules | Prevents unauthorized data access |
| 5 | BUG-05: Remove nested `MaterialApp` widgets | Fixes broken navigation across all screens |
| 6 | SEC-06: Secure push notification endpoint | Prevents notification spam / phishing |
| 7 | BUG-03: Fix login field check (password -> emailPhone) | Fixes authentication for all users |
| 8 | BUG-07: Fix `NotificationModel.fromMap()` defaults | Prevents null-type crash on missing data |
| 9 | SEC-01: Move Firebase credentials to config | Prevents credential exposure in VCS |
| 10 | BUG-28: Add try-catch to all Firebase operations | Prevents unhandled exception crashes |
