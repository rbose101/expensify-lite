# Expensify Lite

A personal finance app built with Flutter. Track income and expenses, set category budgets and see where your money goes.

Backend: [expensify-lite_backend](https://github.com/rbose101/expensify-lite_backend)

## Features

- **Accounts:** register, log in and stay signed in
- **Dashboard:** total balance, income and expense summaries, last 7 days of spending, recent transactions
- **Transactions:** add, edit and delete, with category, date and note; filter by income, expense or category
- **Categories:** create your own with custom icons and colours
- **Budgets:** set a limit per category and follow overall progress
- **Analytics:** donut chart and category breakdown, by month or all time
- **Settings:** update your profile, password and currency (INR, USD, EUR, GBP, JPY)

## Tech stack

| Purpose | Package |
|---|---|
| Framework | Flutter (Dart SDK 3.13.1 or newer) |
| State management | `provider` |
| Networking | `http` |
| Charts | `fl_chart` |
| Session storage | `shared_preferences` |
| Configuration | `flutter_dotenv` |

## Project structure

```
lib/
├── api/         # REST API calls
├── constants/   # Colours, icons, currencies
├── models/      # Transaction, category and budget models
├── pages/       # App screens
├── providers/   # App state
├── widgets/     # Reusable UI
└── main.dart
```

## Getting started

1. Clone and install:

   ```bash
   git clone https://github.com/rbose101/expensify-lite.git
   cd expensify-lite
   flutter pub get
   ```

2. Create a `.env` file in the project root:

   ```
   API_URL=https://your-app.onrender.com/api
   ```

   For a local backend, use `http://10.0.2.2:3000/api` on the Android emulator or `http://localhost:3000/api` on the iOS simulator. Do not put secrets in this file, because it is bundled into the app.

3. Run:

   ```bash
   flutter run
   ```

## Build an APK

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Release builds are currently signed with the debug key; add your own signing config before publishing to a store.
