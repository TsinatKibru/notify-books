# NotifiBooks - Automatic Financial Bookkeeping

An Android app that automatically tracks financial transactions from SMS and notifications for Ethiopian financial services (Telebirr, CBE Birr, Awash Bank, etc.).

## ✅ Implemented (Complete - Phase 1 & 2)

### Core Infrastructure
- ✅ Project structure with proper layering
- ✅ SQLite database with transactions and parser_patterns tables
- ✅ Transaction and ParserPattern models
- ✅ Database repositories with CRUD operations
- ✅ Duplicate detection logic
- ✅ Built-in regex patterns seeded in database

### Notification Parsing Engine
- ✅ NotificationParser with regex matching
- ✅ Package name to source mapping
- ✅ Financial keyword filtering
- ✅ Amount extraction and validation
- ✅ Description extraction logic
- ✅ Support for 8 built-in patterns

### State Management (Riverpod)
- ✅ Transaction providers with filtering
- ✅ Summary and monthly summary providers
- ✅ Analytics provider with weekly breakdown
- ✅ Parser pattern providers
- ✅ Refresh mechanism

### UI - Home Screen
- ✅ Balance card with total tracked balance
- ✅ Income/Expense mini cards
- ✅ Monthly summary row
- ✅ Filter chips (All, Credits, Debits, Sources)
- ✅ Transaction list with date dividers
- ✅ Transaction tiles with icons and formatting
- ✅ Greeting header with time-based message

### UI - Manual Entry
- ✅ Bottom sheet modal
- ✅ Amount input with validation
- ✅ Credit/Debit toggle
- ✅ Description input (max 80 chars)
- ✅ Source dropdown
- ✅ Date/Time picker
- ✅ Form validation
- ✅ Database insertion

### UI - Analytics Screen
- ✅ Month selector with left/right arrows
- ✅ Weekly bar chart using fl_chart
- ✅ Source breakdown table
- ✅ Net balance footer

### UI - History Screen
- ✅ Search bar with text filter
- ✅ Date range picker (From/To)
- ✅ Type filter (Credits/Debits)
- ✅ Source dropdown filter
- ✅ Transaction list
- ✅ CSV export button in AppBar

### UI - Settings Screen
- ✅ Notification access permission section
- ✅ Service status indicator
- ✅ Export all data (CSV)
- ✅ Clear all transactions with confirmation
- ✅ About section with app version

### Utilities
- ✅ Currency formatter (ETB with sign/without)
- ✅ Date formatter (time, date, dividers)
- ✅ CSV exporter with share functionality
- ✅ Theme with design tokens from spec

### Android Native
- ✅ NotificationListenerService (Kotlin)
- ✅ MainActivity with BroadcastReceiver
- ✅ AndroidManifest with permissions
- ✅ Background service configuration
- ✅ Build successful (APK generated)

## 🚧 To Be Implemented (Phase 3 - Polish & Advanced Features)

### Background Service Integration
- [ ] Complete MethodChannel bridge between Kotlin and Dart
- [ ] Real-time notification processing
- [ ] Foreground service with notification
- [ ] Boot receiver implementation
- [ ] Service status indicator update

### Additional Features
- [ ] Onboarding flow (first launch)
- [ ] Transaction detail bottom sheet
- [ ] Amharic language support for parsing
- [ ] SMS permission and parsing
- [ ] Custom pattern editor in Settings
- [ ] Active sources toggle in Settings
- [ ] Dark mode support

### Testing & Polish
- [ ] Unit tests for parser
- [ ] Widget tests for screens
- [ ] Integration tests
- [ ] Error handling improvements
- [ ] Loading states refinement
- [ ] Empty states enhancement
- [ ] Performance optimization
- [ ] Real device testing with actual banks

## Project Structure

```
lib/
├── core/
│   ├── db/
│   │   ├── database_helper.dart          ✅
│   │   ├── transaction_repository.dart   ✅
│   │   └── parser_pattern_repository.dart ✅
│   ├── models/
│   │   ├── transaction_model.dart        ✅
│   │   └── parser_pattern_model.dart     ✅
│   ├── parser/
│   │   └── notification_parser.dart      ✅
│   ├── providers/
│   │   ├── transaction_provider.dart     ✅
│   │   ├── analytics_provider.dart       ✅
│   │   └── parser_pattern_provider.dart  ✅
│   ├── services/
│   │   └── background_service.dart       ✅
│   ├── theme/
│   │   └── app_theme.dart                ✅
│   └── utils/
│       ├── currency_formatter.dart       ✅
│       ├── date_formatter.dart           ✅
│       └── csv_exporter.dart             ✅
├── features/
│   ├── home/
│   │   ├── home_screen.dart              ✅
│   │   └── widgets/                      ✅
│   ├── manual_entry/
│   │   └── manual_entry_sheet.dart       ✅
│   ├── analytics/                        🚧 TODO
│   ├── history/                          🚧 TODO
│   └── settings/                         🚧 TODO
└── main.dart                             ✅

android/
└── app/src/main/
    ├── kotlin/.../
    │   ├── NotificationService.kt        ✅
    │   └── MainActivity.kt               ✅
    └── AndroidManifest.xml               ✅
```

## Getting Started

### Prerequisites
- Flutter 3.x SDK
- Android SDK (API 26+)
- Android Studio or VS Code with Flutter extension

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Generate any required files (if using code generation in future):
```bash
flutter pub run build_runner build
```

3. Run the app:
```bash
flutter run
```

### Granting Notification Access

The app requires notification access permission to function:
1. Open Settings > Apps > Special App Access > Notification Access
2. Enable NotifiBooks
3. Return to the app

## Supported Financial Services

- **Telebirr** - Ethiopia's mobile money service
- **CBE Birr** - Commercial Bank of Ethiopia mobile banking
- **Awash Bank** - Awash Bank mobile banking
- **Dashen Bank** - Dashen Bank mobile banking
- **SMS** - Generic SMS-based bank notifications

## Built With

- **Flutter 3.x** - UI framework
- **Riverpod** - State management
- **SQLite (sqflite)** - Local database
- **flutter_background_service** - Background processing
- **fl_chart** - Charts and analytics
- **share_plus** - CSV export
- **intl** - Internationalization and formatting

## License

Proprietary - MisrakLabs

## Version

v1.0.0 - Initial Implementation (Phase 1)
