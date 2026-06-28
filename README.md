# SparkQuote ⚡

SparkQuote is a modern, high-fidelity Material 3 Flutter mobile application designed to inspire. It displays a curated stream of random inspirational quotes, allows managing the collection via a local SQLite database (CRUD), supports saving favorites, provides dynamic text search, copy/share capabilities, and features elegant Light and Dark themes.

## Key Features

1. **Elegant Material 3 Design**:
   - Curated harmonious color palettes (Deep Purple & Purple Accent).
   - Glassmorphic card styling with linear gradients and modern typography from **Google Fonts** (Outfit & Inter).
   - Dynamic, subtle micro-animations (e.g., tactile button scaling on tap, rotating theme transition, scale-animated favorite toggles).
2. **Pre-Populated Local Database**:
   - Structured local SQLite database managed via `sqflite`.
   - Pre-seeded on first launch with **50 hand-picked inspirational quotes** from historical and contemporary figures.
3. **Robust State Management**:
   - Uses the **Provider** pattern to decouple states and logic.
   - Smart random quote selector ensuring **non-consecutive duplicate prevention**.
   - Theme toggle that dynamically adjusts color schemes on the fly.
4. **Interactive CRUD Dashboard**:
   - Real-time search filters to search quotes or authors.
   - List operations including **Swipe-to-Delete** with a convenient **Undo SnackBar** action.
   - Input forms in bottom sheets with interactive form field validation.
5. **System Integrations**:
   - Copy quote text along with the author name directly to the device clipboard.
   - Native device sharing utilizing `share_plus`.

---

## Technical Stack & Dependencies

- **Core Framework**: Flutter 3.41.1 / Dart 3.11.0
- **State Management**: `provider: ^6.1.2`
- **Database**: `sqflite: ^2.3.3` (SQLite)
- **Local Paths**: `path_provider: ^2.1.3`
- **Social Sharing**: `share_plus: ^10.1.3`
- **Typography**: `google_fonts: ^6.2.1`

---

## Directory Structure

```
lib/
├── models/
│   └── quote.dart             # Quote model class (serialization/deserialization)
├── providers/
│   └── quote_provider.dart    # State notifier (business logic, states, and selection)
├── repositories/
│   └── quote_repository.dart  # Data layer abstraction
├── screens/
│   ├── home_screen.dart       # Landing screen with main presentation quote card
│   └── manage_quotes_screen.dart # CRUD management dashboard and form sheets
├── services/
│   └── database_helper.dart   # SQLite database helper and seeding script
├── utils/
│   └── constants.dart         # Style guidelines, theme colors, and parameters
└── main.dart                  # App bootstrap entry point
```

---

## Getting Started & Run Instructions

### Prerequisites
Make sure you have Flutter installed and configured on your system. You can verify your environment configuration by running:
```bash
flutter doctor
```

### Installation Steps
1. Navigate to the project root directory.
2. Fetch package dependencies:
   ```bash
   flutter pub get
   ```

### Running the App
Start the application on your connected mobile device or emulator:
```bash
flutter run
```

### Verification & Testing
Execute the unit test suite to verify model serialization and non-consecutive random picker logic:
```bash
flutter test
```
To run static analysis:
```bash
flutter analyze
```
