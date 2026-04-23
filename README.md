# 🏰 Castle Black — Password Manager

A fortress-grade Flutter password manager with AutoFill service integration and multi-source import.

---

## 📁 Project Structure
```
Castle_black/
├── lib/
│   └── main.dart              ← Main app (single file, fully self-contained)
├── android/
│   └── CastleBlackAutofillService.kt   ← Android AutoFill service
├── pubspec.yaml
└── README.md
```

---

## ✨ Features

### 🔐 Vault
- PIN + Biometric lock screen (shake animation on wrong PIN)
- Password visibility toggle per entry
- Password strength indicator (Weak / Fair / Strong)
- Favorite entries
- Categories: Personal, Work, Entertainment, Shopping
- Add / Edit / Delete entries with confirmation dialogs
- Auto password generator (20-char secure random)
- Copy password to clipboard

### 💳 Cards
- Visual credit card UI (Visa / Mastercard / Amex)
- Masked card numbers with reveal toggle
- Copy card number to clipboard
- Steel/dark color themes matching the brand

### 📥 Import from Other Password Managers
Supports 6 sources:
| Source | Format |
|--------|--------|
| **LastPass** | CSV (url, username, password, name, grouping) |
| **Chrome / Safari** | CSV (name, url, username, password) |
| **Bitwarden** | JSON (full vault export) |
| **1Password** | CSV (title, url, username, password) |
| **Dashlane** | CSV |
| **Keeper** | CSV |

Import via:
- **Pick File** → Uses `file_picker` package to open CSV/JSON
- **Paste Text** → Paste exported data directly into the app
- Live preview shows entries before confirming import

### 🤖 AutoFill Service (Popup on Other Apps)
Automatically fills username & password on any app's login screen.

#### Android Setup
1. Copy `CastleBlackAutofillService.kt` to `android/app/src/main/kotlin/com/Castleblack/app/`
2. Add to `AndroidManifest.xml`:
```xml
<service
  android:name=".CastleBlackAutofillService"
  android:exported="true"
  android:label="Castle Black"
  android:permission="android.permission.BIND_AUTOFILL_SERVICE">
  <intent-filter>
    <action android:name="android.service.autofill.AutofillService" />
  </intent-filter>
  <meta-data
    android:name="android.autofill"
    android:resource="@xml/autofill_service_config" />
</service>
```
3. Create `android/app/src/main/res/xml/autofill_service_config.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<autofill-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:settingsActivity="com.Castleblack.app.MainActivity" />
```

#### iOS Setup
1. Add AutoFill Credential Provider extension target in Xcode
2. Implement `ASCredentialProviderViewController`
3. Enable the `AutoFill Credential Provider` capability

#### Enabling in Settings Screen
The app has a **Setup AutoFill** flow:
- Settings → AutoFill → tap toggle → launches device AutoFill settings
- Step-by-step guide shown in the setup sheet

---

## 🚀 Getting Started

```bash
# Install dependencies
flutter pub get

# Run on device
flutter run

# Build release APK
flutter build apk --release
```

### Required Packages
```yaml
local_auth: ^2.1.8          # Biometric
flutter_secure_storage: ^9.0.0  # Encrypted storage
file_picker: ^6.1.1         # Import files
permission_handler: ^11.2.0  # Overlay permissions
```

---

## 🎨 Design Theme
Derived directly from the Castle Black logo:
| Token | Value | Use |
|-------|-------|-----|
| `CB.bg` | `#080809` | App background |
| `CB.surface` | `#0F0F11` | Cards, tiles |
| `CB.steel` | `#5C5C66` | Icons, borders |
| `CB.steelLight` | `#B8B8C4` | Buttons, active states |
| `CB.silverBright` | `#EEEEF5` | Primary text highlights |
| `CB.steelDark` | `#3A3A42` | Surfaces, gradients |

---

## 🔒 Security Notes
- PIN is demo-hardcoded as `1234` — replace with `flutter_secure_storage` in production
- Passwords are stored in-memory — add `flutter_secure_storage` for persistence
- AutoFill service launches an auth intent before filling — users must unlock first
- No data is transmitted externally
