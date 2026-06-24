# NotifiBooks 📱💰

<div align="center">
  
**Automatic Financial Bookkeeping for Ethiopian Banking**

*Track your money effortlessly - every transaction captured automatically from bank notifications*

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-Proprietary-red.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android-green.svg)](https://www.android.com/)

</div>

---

## 🌟 Overview

NotifiBooks is a smart financial tracking app designed specifically for Ethiopian banking users. It automatically captures and categorizes your financial transactions by reading bank notifications from:

- 💳 **Telebirr** - Mobile money transfers and payments
- 🏦 **CBE Birr** - Commercial Bank of Ethiopia transactions  
- 🏛️ **Awash Bank** - Account debits and credits
- 💼 **Dashen Bank** - Mobile banking transactions
- 🏢 **Bank of Abyssinia** - Account activities
- 📱 **SMS Banking** - Any bank using SMS notifications

### ✨ Key Features

✅ **Zero Manual Entry** - Transactions captured automatically from notifications  
✅ **Smart Categorization** - Intelligent source detection from 5+ banks  
✅ **Powerful Analytics** - Weekly charts, monthly summaries, source breakdowns  
✅ **Advanced Filtering** - Search, date ranges, type, and source filters  
✅ **Receipt Links** - One-tap access to bank receipts from notifications  
✅ **Data Export** - Export to CSV for accounting software  
✅ **Beautiful UI** - Modern design with teal/red color scheme  
✅ **Privacy First** - All data stored locally on your device  

---

## 📸 Screenshots

<div align="center">

### Home Screen
<img src="home_screen.jpg" alt="Home Screen" width="250"/>

*Balance overview with automatic transaction tracking*

### Analytics Dashboard
<img src="analytics.jpg" alt="Analytics" width="250"/>

*Weekly charts and source breakdown by bank*

### Transaction History
<img src="history.jpg" alt="History" width="250"/>

*Advanced filtering with date ranges and search*

### Transaction Detail
<img src="transactiondetail.jpg" alt="Transaction Detail" width="250"/>

*Full transaction info with receipt link access*

</div>

---

## 🚀 Quick Start

### Prerequisites

- Flutter 3.0+ SDK
- Android SDK (API 26+, Android 8.0 Oreo or higher)
- Physical Android device (notification listener doesn't work well in emulators)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd book-keep
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Build and install**
```bash
# For debug (development)
flutter run

# For release (production)
flutter build apk --release
```

4. **Install on device**
```bash
# Install the generated APK
adb install build/app/outputs/flutter-apk/app-release.apk
```

### 🔐 Granting Permissions

**Critical:** The app requires notification access to function:

1. Open **Settings → Notification Access** (or search "Notification Access")
2. Find **NotifiBooks** in the list
3. Toggle it **ON**
4. Confirm the permission
5. Return to the app

**Note:** Some phones (especially TECNO, Infinix) require force-stopping the app and restarting after granting permission.

---

## 🏗️ Architecture

### Tech Stack

- **Framework:** Flutter 3.x with Material 3
- **State Management:** Riverpod (Provider-based)
- **Database:** SQLite (sqflite) with migrations
- **Charts:** fl_chart for analytics
- **Native:** Kotlin for notification listener service

### Project Structure

```
lib/
├── core/
│   ├── db/                    # Database helpers and repositories
│   ├── models/                # Data models (Transaction, ParserPattern)
│   ├── parser/                # Notification parsing engine
│   ├── providers/             # Riverpod state management
│   ├── services/              # Background and notification services
│   ├── theme/                 # App-wide theming
│   └── utils/                 # Formatters, exporters, utilities
├── features/
│   ├── home/                  # Main screen with balance & transactions
│   ├── analytics/             # Charts and breakdowns
│   ├── history/               # Full transaction list with filters
│   ├── manual_entry/          # Add transactions manually
│   ├── settings/              # App settings and data management
│   └── transaction_detail/    # Transaction info bottom sheet
└── main.dart                  # App entry point

android/
└── app/src/main/
    ├── kotlin/
    │   ├── NotificationService.kt   # Notification listener
    │   └── MainActivity.kt          # Main activity with MethodChannel
    └── AndroidManifest.xml          # Permissions and services
```

---

## 📚 Features Deep Dive

### 🏠 Home Screen
- **Real-time Balance**: Total tracked balance across all sources
- **Monthly Summary**: Current month's income and expenses
- **Transaction Feed**: Latest transactions with date dividers
- **Filter Chips**: Quick filters for credits, debits, and sources
- **Auto-refresh**: Updates immediately when new notifications arrive

### 📊 Analytics
- **Monthly View**: Navigate between months with arrows
- **Weekly Charts**: Bar chart showing credits vs debits per week
- **Source Breakdown**: Table showing totals per bank/source
- **Net Balance**: Overall financial position for the month
- **Empty State**: Friendly message when no data available

### 📜 History
- **Full Search**: Text search across all transaction descriptions
- **Date Range Filter**: Select custom start and end dates
- **Type Filter**: Credits only, debits only, or both
- **Source Filter**: Filter by specific bank or payment method
- **Export**: Share filtered data as CSV file
- **Date Grouping**: Transactions organized by day

### ⚙️ Settings
- **Permission Helper**: Direct link to notification access settings
- **Service Status**: Shows if listener is active
- **Export All Data**: Download complete transaction history
- **Clear Data**: Delete all transactions (with confirmation)
- **About**: App version and credits

### 💳 Transaction Detail
- **Full Information**: Amount, source, date, time, transaction ID
- **Original Message**: See the complete notification text
- **Copy Message**: Copy notification for reference
- **Receipt Link**: Open bank receipt in browser (when available)
- **Smart Detection**: Auto-extracts receipt URLs from notifications

---

## 🧠 Smart Parsing Engine

### How It Works

1. **Notification Received** → NotificationService captures it
2. **Keyword Filter** → Checks for financial terms (ETB, Birr, credited, debited)
3. **Content Analysis** → Detects bank from message content (URLs, signatures, contact numbers)
4. **Regex Matching** → Extracts amount using bank-specific patterns
5. **Source Priority** → Content detection > Package name > Pattern label
6. **Save to Database** → Stores with timestamp, description, and raw text

### Supported Patterns

| Bank | Credit Pattern | Debit Pattern |
|------|---------------|---------------|
| **Telebirr** | "received ETB X from" | "paid ETB X", "bundle of X Birr" |
| **CBE** | "credited with ETB X" | "debited ETB X" |
| **Awash** | "credited with ETB X" | "transferred ETB X", "debited by ETB X" |
| **BOA** | "account credited ETB X" | "account debited ETB X" |
| **Generic** | "credited/deposited/received X" | "debited/withdrawn/paid X" |

### Content-Based Detection

The parser intelligently identifies the source even from SMS by looking for:
- **Bank of Abyssinia**: "Bank of Abyssinia", "bankofabyssinia.com", "call 8397"
- **CBE**: "Commercial Bank of Ethiopia", "apps.cbe.com", "Thank you for banking with CBE"
- **Awash**: "Awash Bank", "awashpay.awashbank.com", "Contact Center 8980"
- **Telebirr**: "Ethio telecom", "transactioninfo.ethiotelecom.et"

---

## 🔧 Configuration

### Database Versions

The app uses SQLite with migrations:
- **v1**: Initial schema with transactions and parser_patterns tables
- **v2**: Updated regex patterns for better accuracy
- **v3**: Added Bank of Abyssinia support
- **v4**: Improved BOA patterns and reordered for priority

### Adding New Banks

To support a new bank, update `lib/core/db/database_helper.dart`:

```dart
{
  'name': 'New Bank Credit',
  'pattern': r'credited.*?ETB\s+([\d,]+\.?\d*)',
  'transaction_type': 'credit',
  'source_label': 'newbank',
  'is_builtin': 1,
  'is_active': 1,
}
```

And add to `NotificationParser._detectSourceFromContent()`:

```dart
if (lowerText.contains('new bank') || lowerText.contains('newbank.com')) {
  return 'newbank';
}
```

---

## 🐛 Troubleshooting

### Issue: Notifications not being captured

**Solutions:**
1. Verify notification access is enabled in Settings
2. Force stop the app and restart it
3. On TECNO/Infinix phones, disable "AutoStart Limit"
4. Check if bank notifications are enabled in the bank app

### Issue: Wrong source detected

**Solutions:**
1. Check if notification contains bank-specific keywords
2. Verify pattern order in database (more specific patterns first)
3. Test with Settings → Test Parser (if available)
4. Check logs: `adb logcat | grep NotifiBooks`

### Issue: Google Play Protect blocks app

**Solutions:**
1. Tap "Got it" to proceed anyway
2. Or disable Play Protect temporarily in Play Store settings
3. This happens because app reads notifications and opens URLs

### Issue: Receipt links don't open

**Solutions:**
1. Ensure `<queries>` is in AndroidManifest.xml
2. Check internet connection
3. Some bank receipts are slow to load - be patient
4. Try copying the link and opening in browser manually

---

## 🔒 Privacy & Security

- ✅ **All data stored locally** - No cloud sync, no external servers
- ✅ **No analytics or tracking** - Your data stays on your device
- ✅ **Open source logic** - Notification parsing is transparent
- ✅ **No internet required** - Works completely offline (except receipt links)
- ✅ **Minimal permissions** - Only notification access required

**Permissions Used:**
- `BIND_NOTIFICATION_LISTENER_SERVICE` - Read bank notifications
- `INTERNET` - Open receipt links in browser
- `FOREGROUND_SERVICE` - Keep notification listener active

---

## 📝 Development Notes

### Database Schema

**transactions** table:
```sql
- id: INTEGER PRIMARY KEY
- amount: REAL
- type: TEXT (credit/debit)
- description: TEXT
- source: TEXT (telebirr, cbe, awash, boa, etc.)
- timestamp: INTEGER (Unix epoch milliseconds)
- raw_text: TEXT (original notification)
- package_name: TEXT (app that sent notification)
- is_manual: INTEGER (0/1)
- created_at: INTEGER
```

**parser_patterns** table:
```sql
- id: INTEGER PRIMARY KEY
- name: TEXT
- pattern: TEXT (regex)
- transaction_type: TEXT
- source_label: TEXT
- is_builtin: INTEGER (0/1)
- is_active: INTEGER (0/1)
```

### Build Configurations

**Debug build:**
```bash
flutter run
# or
flutter build apk --debug
```

**Release build:**
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

**Release notes:**
- R8 full mode disabled due to class shrinking issues
- ProGuard rules added for Flutter and notification service
- Adaptive icon with teal background generated

---

## 🗺️ Roadmap

### Phase 1: Core Functionality ✅ COMPLETE
- [x] Database structure and repositories
- [x] Notification parser with regex
- [x] All 5 main screens (Home, Analytics, History, Settings, Manual Entry)
- [x] Transaction detail view
- [x] CSV export
- [x] Notification listener service

### Phase 2: UI/UX Polish ✅ COMPLETE
- [x] Empty states for all screens
- [x] Filter and search functionality
- [x] Date range selector
- [x] Receipt link extraction and opening
- [x] Content-based source detection
- [x] FittedBox for large numbers
- [x] Improved color scheme

### Phase 3: Advanced Features 🚧 IN PROGRESS
- [ ] Onboarding flow for first-time users
- [ ] Transaction categories (food, transport, utilities)
- [ ] Budget tracking and alerts
- [ ] Recurring transaction detection
- [ ] Monthly expense trends
- [ ] Dark mode support

### Phase 4: Localization 📅 PLANNED
- [ ] Amharic language support
- [ ] Amharic notification parsing
- [ ] Ethiopian calendar integration
- [ ] Multi-language settings

### Phase 5: Cloud & Sync 📅 FUTURE
- [ ] Optional cloud backup
- [ ] Multi-device sync
- [ ] Web dashboard
- [ ] Shared accounts/family mode

---

## 👥 Contributing

This is a proprietary project by MisrakLabs. For inquiries, please contact the development team.

---

## 📄 License

**Proprietary License** - © 2026 MisrakLabs  
All rights reserved. Unauthorized copying or distribution is prohibited.

---

## 📞 Support

For issues, feature requests, or questions:
- Email: support@misraklabs.com (if available)
- Create an issue in the repository
- Check the troubleshooting section above

---

## 🙏 Acknowledgments

- Built with ❤️ for Ethiopian banking users
- Designed to solve real-world financial tracking challenges
- Inspired by the need for automatic bookkeeping in Ethiopia

---

**Version:** 1.0.0  
**Last Updated:** June 2026  
**Platform:** Android 8.0+ (API 26+)

