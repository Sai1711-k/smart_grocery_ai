# Smart Grocery AI — Flutter Mobile App

Native Flutter application replacing the previous Capacitor WebView wrapper.

## Application Details

| Property | Value |
|---|---|
| Application ID | `com.smartgrocery.ai` |
| Application Name | Smart Grocery AI |
| Backend URL | https://smart-grocery-ai-beige.vercel.app |
| Min SDK | Flutter default (21) |
| Target SDK | Flutter default (34) |

---

## Prerequisites

Install Flutter SDK (3.19+):

```
https://docs.flutter.dev/get-started/install/windows
```

Verify installation:

```powershell
flutter doctor
```

All required items must be ✅ (Flutter, Dart, Android toolchain).

---

## Setup

From `apps/mobile/`:

```powershell
flutter pub get
```

---

## Development

```powershell
# Run on connected device or emulator
flutter run

# Run with specific device
flutter run -d <device-id>

# List connected devices
flutter devices
```

---

## Analysis & Tests

```powershell
# Static analysis
flutter analyze

# Run all tests
flutter test

# Run specific test file
flutter test test/models_test.dart
flutter test test/services_test.dart
flutter test test/providers_test.dart
flutter test test/widget_test.dart
```

---

## Build APK

```powershell
# Debug APK (for testing)
flutter build apk --debug

# Release APK (requires signing config)
flutter build apk --release

# Split APKs by ABI (smaller size)
flutter build apk --release --split-per-abi
```

Output location:
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## Build AAB (Google Play)

```powershell
flutter build appbundle --release
```

Output location:
```
build/app/outputs/bundle/release/app-release.aab
```

---

## Release Signing

Create a keystore before building release:

```powershell
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smartgrocery
```

Add to `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=smartgrocery
storeFile=../key.jks
```

Update `android/app/build.gradle` to reference the keystore.

---

## Project Structure

```
apps/mobile/
├── lib/
│   ├── main.dart                    # Entry point
│   ├── app/
│   │   ├── app.dart                 # App + provider setup
│   │   ├── routes.dart              # go_router routes
│   │   └── theme.dart               # Brand colours, text styles
│   ├── models/                      # Dart data models
│   │   ├── user.dart
│   │   ├── product.dart             # Product + Category
│   │   ├── cart_item.dart
│   │   ├── order.dart
│   │   ├── user_preferences.dart
│   │   └── diet_item.dart           # AI planner catalog
│   ├── services/                    # API + storage layer
│   │   ├── api_service.dart         # Base HTTP client
│   │   ├── auth_service.dart
│   │   ├── product_service.dart     # Fetches from Vercel + fallback
│   │   ├── cart_service.dart
│   │   ├── order_service.dart
│   │   └── storage_service.dart     # flutter_secure_storage + SharedPrefs
│   ├── providers/                   # ChangeNotifier state
│   │   ├── auth_provider.dart
│   │   ├── cart_provider.dart
│   │   ├── product_provider.dart
│   │   └── preferences_provider.dart
│   ├── screens/
│   │   ├── splash/                  # Animated splash
│   │   ├── auth/                    # Login, Register, OTP, ForgotPassword
│   │   ├── home/                    # Home feed + categories tab
│   │   ├── products/                # ProductDetail
│   │   ├── cart/                    # Cart, Address, Payment
│   │   ├── orders/                  # Orders (Active + History)
│   │   ├── ai_planner/              # AI Smart Diet Bundle
│   │   ├── profile/                 # Profile + settings hub
│   │   └── settings/                # 6 settings sub-screens
│   ├── widgets/
│   │   ├── product_card.dart
│   │   └── app_bottom_nav.dart
│   └── utils/
│       └── constants.dart
├── android/                         # Flutter Android project
│   ├── app/
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       ├── kotlin/com/smartgrocery/ai/MainActivity.kt
│   │       └── res/
│   ├── build.gradle
│   ├── settings.gradle
│   └── gradle.properties
├── assets/
│   ├── images/
│   └── icons/
├── test/
│   ├── models_test.dart
│   ├── services_test.dart
│   ├── providers_test.dart
│   └── widget_test.dart
└── pubspec.yaml
```

---

## Screens

| Screen | Route |
|---|---|
| Splash | `/` |
| Login | `/login` |
| Register | `/register` |
| OTP Verify | `/otp` |
| Forgot Password | `/forgot-password` |
| Home + Categories | `/home` |
| Product Detail | `/product/:id` |
| Cart | `/cart` |
| Delivery Address | `/address` |
| Payment | `/payment` |
| Orders | `/orders` |
| Profile | `/profile` |
| AI Diet Planner | `/ai-planner` |
| Health & Budget | `/settings/health-budget` |
| Delivery Addresses | `/settings/addresses` |
| Payment Methods | `/settings/payments` |
| Notifications | `/settings/notifications` |
| App Settings | `/settings/app` |
| Help & Support | `/settings/help` |

---

## What Was Removed (Capacitor)

- `webview_flutter` dependency
- `geolocator` dependency (not needed)
- Old `main.dart` WebView wrapper code
- The app no longer loads `https://smart-grocery-ai-beige.vercel.app` inside a WebView

## What Was Preserved

- The existing **backend** (`apps/backend/`) — unchanged
- The existing **web app** (`apps/web/`, `frontend/`) — unchanged
- All **API endpoints** — called directly via HTTP from Flutter
- All **product data** — fetched from `https://smart-grocery-ai-beige.vercel.app/api/products`
- All **AI functionality** — local diet filtering (mirrors smart-planner.tsx)
- All **authentication** — OTP email flow via backend
- All **existing tests** — Selenium, Appium, load tests unchanged
