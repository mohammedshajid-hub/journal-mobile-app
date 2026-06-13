# Office Life Tracker

**Office Life Tracker** is a complete, beautiful, and offline-first Flutter mobile application tailored for office workers to manage habits, log daily expenses, maintain a personal journal, and visualize their productivity trends.

This application is built with modern Material 3 aesthetics, featuring fluid micro-animations, customizable dark/light modes, interactive metrics, and high-performance offline local storage.

---

## Features

### 1. Dashboard
- **Welcome Panel**: Clean header showing today's formatted date.
- **Aggregated Stats**: High-level daily totals showing today's completed habits, spending summaries, monthly budgets, and journal status.
- **Quick Actions**: Add an expense, create a habit, or write a journal entry in one tap.
- **Today's Focus Habits**: Interactive list of today's habits to check them off directly from the dashboard.

### 2. Habit Tracker
- **Streak Counters**: Live flame indicator (`🔥`) counting consecutive completion days.
- **Progress Tracking**: Completion details indicating target amounts for each habit.
- **Custom Habit Builder**: Customize habits with a color theme palette and descriptive icon grid.
- **Historical Heatmap Calendar**: Navigate months and tap individual calendar cells to toggle historical completion status.

### 3. Expense Tracker
- **Finance Summaries**: Track monthly spent budget totals versus daily expenditures.
- **Category Filter Chips**: A horizontal scrolling row of custom chips (Food, Transport, Office, Bills, etc.) with custom icon/color identifiers.
- **Date Filter Selector**: Filter logs by All Time, Today, Yesterday, Last 7 Days, This Month, or Custom Date Ranges.
- **Detailed Form**: Edit amounts, categories, notes, custom dates, and payment methods.

### 4. Daily Journal
- **Mood Logging**: Select daily moods (Excellent, Good, Normal, Bad, Stressed) with custom colored emoji avatars.
- **Content Search**: Locate past journal titles or descriptions immediately with text queries.
- **Entry Calendar**: Highlighted calendar indicating days containing recorded entries; tap days to filter lists.

### 5. Analytics & Reports
- **Productivity Score**: Dynamic rating (0-100) calculated from today's habit completions, streaks, and journal logs.
- **Expense Pie Chart**: Categorized distribution showing cost share percentages.
- **Weekly Spend Trend**: Bar chart detailing financial spending patterns over the last 7 days.
- **Weekly Habit Completions**: Bar chart indicating completion count consistency over the week.

### 6. Settings
- **Theme Selection**: Seamlessly toggle between Light, Dark, or System themes.
- **JSON Backup Export/Import**: Backup database as a `.json` file to restore or transfer to other devices.
- **Local Cache Actions**: Fast restore points stored in local application memory.
- **Database Wipe**: Reset configuration and data through a secure delete warning dialog.

---

## Directory Structure (Clean Feature-based Architecture)

The codebase is organized in accordance with Clean Architecture patterns, split by feature slices:

```
lib/
├── core/
│   ├── theme/          # Material 3 ColorScheme definitions (app_theme.dart)
│   ├── storage/        # Hive initialization and backup/restore helpers (hive_storage.dart)
│   └── widgets/        # Reusable custom cards and buttons (custom_card.dart, custom_button.dart)
│
└── features/
    ├── main/           # Shell container managing bottom navigation tabs (main_screen.dart)
    ├── dashboard/      # Welcome dashboard widgets and action grids (dashboard_screen.dart)
    ├── habit/          # Habit models, lists, calendar details, and providers
    ├── expense/        # Expense models, filters, forms, and financial providers
    ├── journal/        # Journal models, entry editors, search views, and mood widgets
    ├── analytics/      # fl_chart implementations (pie/bar charts) and scores
    └── settings/       # JSON file imports/exports, wipes, and theme providers
```

---

## Setup & Execution Instructions

### Prerequisites
- **Flutter SDK**: Install the latest stable version of Flutter (v3.0.0 or higher).
- **Android Device/Emulator**: Android SDK configured.

### Local Setup Steps

1. **Clone/Open Project**: Ensure this directory is opened in your terminal or IDE.
2. **Retrieve Dependencies**:
   Run the following command to download the packages:
   ```bash
   flutter pub get
   ```
3. **Run the Application**:
   Connect your Android emulator or physical device and execute:
   ```bash
   flutter run
   ```
4. **Generate Release Build (APK)**:
   To build a production-ready APK:
   ```bash
   flutter build apk --release
   ```

---

## Dependencies Configuration (`pubspec.yaml`)
- `flutter_riverpod`: State management and reactive filters.
- `hive_flutter`: High-performance local cache.
- `fl_chart`: Category pie charts and trend bar charts.
- `intl`: Localized date and money formats.
- `uuid`: Secure offline ID generation.
- `path_provider` & `file_picker`: File writing and directory selectors for JSON backups.
