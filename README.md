# GigWork Dollar Tracker 🚗💰

A cross-platform Flutter application (Android, iOS, Web, Desktop) designed specifically for delivery drivers (DoorDash, Uber Eats, Grubhub, Instacart) to quickly evaluate trip offers and track shift profitability on the road.

---

## 🌟 Key Features

### 🧮 Trip Offer Calculator & 10-Key Driving Keypad
- **Quick Evaluation**: Input **Total Offer ($)**, **Total Miles (mi)**, and **Total Minutes (min)** to calculate:
  - **Pay / Mile** (`$ / mi`)
  - **Pay / Hour** (`$ / hr`)
  - **Pay / Minute** (`$ / min`)
  - **Est. Trip Speed** (`mph`)
- **Driving-Friendly Keypad**: Extra-large touch buttons (`56dp` touch targets) in an animated bottom sheet for effortless 1-finger operation while mounted in a vehicle.

---

### 📊 Offer Quality Benchmark Rating Scale
Classifies every incoming offer with visual badges and recommendations:
- **AMAZING OFFER**: $> \$1.20$ / mile
- **GOOD OFFER**: $\ge \$1.00$ / mile (up to $\$1.20$/mi)
- **FAIR OFFER**: $\ge \$0.80$ / mile (up to $\$1.00$/mi)
- **POOR OFFER**: $< \$0.80$ / mile ($< 80\%$ of $\$1.00$/mi threshold)

---

### ⏱️ Driving Session Tracker & Today's Totals
- **Active Shift Timer**: Real-time driving stopwatch (`HH:MM:SS`) with Start, Pause, Reset, and manual duration editing.
- **Auto-Start Feature**: Saving the **first offer of the day** automatically starts the driving shift timer.
- **Session Performance**: Outputs real-time **Session $/Mile** and **Session $/Hour**.
- **Today's Daily Totals**: Tracks Money Earned Today, Miles Today, and Trips Completed Today.

---

### 📋 Saved Offers Log & Corrections
- **Swipe-to-Remove**: Swipe any logged offer left or right to dismiss it, with an instant **UNDO** SnackBar action.
- **Entry Corrections**: Tap the edit icon on any logged offer to correct money, miles, or minutes mistakes.
- **Cumulative Shift Summary**: Displays total shift earnings, total miles, average pay per mile, and average pay per hour.

---

### 📄 Daily & Weekly PDF Report Export
- Generate neatly formatted PDF reports for **Daily Logs**, **Weekly Logs**, or **Complete History**.
- PDF includes shift metadata, summary statistics tables, and itemized trip details.
- Opens native system share sheet to **Email**, save, or print reports.

---

### 🚀 1-Tap App Switcher
- Dedicated AppBar buttons to launch or switch focus to the **Uber Driver** app or **DoorDash** app for seamless turn-by-turn navigation.

---

### 📱 Progressive Web App (PWA) Support
- Web version prompts users on first launch to install the app directly onto their phone's home screen for fast 1-tap access.

---

## 🎨 UI & Design Theme
- **DoorDash Inspired Palette**: Modern Material 3 interface with DoorDash Red (`#FF3008`) action controls and DoorDash Teal (`#00875A`) status accents.
- **Dark & Light Mode**: Toggle between crisp light theme and high-contrast dark theme.

---

## 🛠️ Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev) (Dart)
- **UI Components**: Material 3
- **PDF Generation**: `pdf` & `printing`
- **Deep Linking / App Switcher**: `url_launcher`
- **PWA Web Interop**: `dart:js_interop`

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.12.2 or higher)

### Run Locally

1. Clone the repository:
   ```bash
   git clone https://github.com/your-repo/gigwork_dollar_tracker.git
   cd gigwork_dollar_tracker
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Build Releases

- **Web (PWA)**: `flutter build web`
- **Android APK**: `flutter build apk --release`
- **Android Bundle**: `flutter build appbundle`
