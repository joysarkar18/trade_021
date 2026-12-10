# 021 Trade — Flutter Trading App

A simulated equity trading application built with Flutter using Clean Architecture, BLoC state management, a single background-isolate live market feed, integer-paise financial math, Hive NoSQL persistence, and full **Dark Mode** and **Light Mode** support.

---

## Flutter & Dart Versions

| Tool | Version |
| :--- | :--- |
| **Flutter** | `3.50.2` (`stable` channel) |
| **Dart** | `3.14.2` |
| **DevTools** | `2.61.0` |

---

## Setup & Run Instructions

No backend, API keys, or external services are required. All market ticks are generated locally in a single long-lived background isolate and persisted locally using Hive and `SharedPreferences`.

### 1. Clone and install dependencies

```bash
git clone <YOUR_GITHUB_REPO_URL>
cd trade_021
flutter pub get
```

### 2. Run the app

```bash
flutter run
```

### 3. Run static analysis & tests

```bash
flutter analyze
flutter test
```

---

## Android APK

- **Download APK:** [Download 021 Trade APK](https://github.com/<YOUR_USERNAME>/<YOUR_REPO>/releases/latest/download/app-release.apk) *(replace with your hosted GitHub Release or Drive link before submitting)*
- **Build locally:**

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

*(A debug build is also generated at `build/app/outputs/flutter-apk/app-debug.apk` during `flutter run`.)*

---

## Features

### 1. Dark & Light Mode
- Full matte black & gold **Dark Mode** and clean crisp **Light Mode** using centralized `AppColors` (`ThemeExtension<AppThemeColors>`) and `AppTypography`.
- Instant theme toggle in the Home header, persisted across app restarts in Hive (`021_trade_app_state_box`).

### 2. Home & Live Market Feed (10 NSE Stocks)
- Covers the 10 assignment instruments: `RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, and `AXISBANK`, plus live `NIFTY 50` and `SENSEX` index cards.
- **Single-isolate simulation**: `MarketDataService` runs one long-lived background isolate emitting batched ticks to `MarketDataRepository`, where each row subscribes strictly to its own `ValueNotifier<StockQuote>`.
- **Configurable tick rate**: Open the Profile sheet from the Home avatar to switch between `1x` (10 ticks/s), `5x` (50 ticks/s), and `10x` (100 ticks/s).
- **Search & filters**: Search by symbol/company and filter by `All Stocks`, `Gainers`, or `Losers`.
- **Quick Watchlist bookmarking**: Add/remove any stock across watchlists directly from Home.

### 3. Watchlist Management
- Create, rename, and delete multiple custom watchlists.
- Add stocks from a 10-instrument picker (`AddStocksSheet`) and remove stocks with Undo support.
- Drag-and-drop custom reordering plus live sorting (`Custom order`, `A–Z`, `Z–A`, `% Change`, `LTP`) with symbol-keyed rows so live quotes stay bound to the right stock.
- Empty states for empty watchlists and search misses.
- Persists watchlists, stock order, and active selection in Hive.

### 4. Stock Detail & Interactive Candlestick Chart
- Tapping any stock on Home or Watchlist opens `StockDetailPage`.
- **OHLC Candlestick & Area Line Chart**: CustomPainter chart with volume histogram bars, right-side price axis, live dashed LTP line, and tap/drag crosshair OHLC readout.
- **Pinch-to-Zoom & Pan**: Two-finger pinch-to-zoom, horizontal pan across history, double-tap to reset zoom, and timeframe switching (`1D`, `1W`, `1M`, `3M`, `1Y`).
- **Day's Range & Position Summary**: Live day high/low range bar, Open/Prev. Close, held shares P&L, and sticky **BUY** / **SELL** actions.

### 5. Buy / Sell Ticket & Animated Confirmation
- Shared `OrderTicketSheet` pre-filled with the selected stock and live-updating LTP.
- Real-time `Quantity × LTP` order value calculation using **integer paise** (`int`, no floating-point drift).
- Inline validation for available wallet balance (Buy, starting balance `₹5,00,000.00`), held share quantity (Sell), and positive whole-number quantities.
- **Animated Order Confirmation Page**: Displays an animated confirmation ring, execution receipt (Order ID, Quantity, Execution Price, Remaining Balance, Timestamp), and quick navigation to **View Portfolio**, **View Orders**, or **Done**.

### 6. Portfolio (Holdings)
- Aggregate `PortfolioSummaryCard` showing `Portfolio Value`, `Invested Value`, `Total P&L` (₹ and %), and `Available Cash`.
- Per-holding live `HoldingRow` cards displaying symbol, quantity, average cost, live LTP, current value, and P&L (₹ and %).
- Live sorting: `P&L (High to Low)` (default), `P&L (Low to High)`, `Symbol (A–Z)`, `Value (High to Low)`, and `Value (Low to High)` with deterministic symbol tie-breaking.
- Tapping any holding opens the pre-filled Buy/Sell ticket; empty state links back to Home.

### 7. Orders History
- Dedicated **Orders** tab showing executed trade volume, Buy/Sell order counts, `All / Buy / Sell` filter pills, and newest-first order cards.
- Tapping any order opens `OrderDetailsSheet` with full execution details, **View Chart**, and **Buy Again** / **Sell Again** actions.

### 8. Session Persistence, Reset & Navigation
- **Login & Sign-Up Flow**: Authentication state (`isLoggedIn` & email) persisted in `SharedPreferences` via `AuthSessionService`; launches directly into the last visited tab when logged in or Login when logged out.
- **Profile Sheet**: Tap the Home profile avatar to adjust tick rate, **Reset Data** (restores default watchlists, clears holdings/orders, resets balance to `₹5,00,000.00`), or **Log Out**.
- **Back Navigation**: System back on Watchlist, Portfolio, or Orders navigates to Home first; pressing back on Home exits the app.

---

## Architecture & Folder Structure

```text
lib/
├── app.dart
├── main.dart
├── core/
│   ├── auth/                # SharedPreferences session service
│   ├── dependency_injection/# GetIt service locator
│   ├── instruments/         # Authoritative 10-stock catalog
│   ├── market_data/         # Background isolate simulation & ValueNotifier store
│   ├── money/               # Integer-paise Indian currency & bps formatting
│   ├── storage/             # Hive NoSQL database & boxes
│   ├── themes/              # Light/dark AppColors, AppTypography, ThemeCubit
│   ├── trading/             # TradingRepository, OrderTicketSheet, OrderConfirmationPage
│   └── widgets/             # FloatingNavBar & MainNavShell
├── features/
│   ├── auth/                # Login & Sign-Up UI + Cubits
│   ├── home/                # Home screen, BSE index card, ProfileActionsSheet
│   ├── orders/              # Orders tab, BLoC, cards, OrderDetailsSheet
│   ├── portfolio/           # Portfolio tab, BLoC, PortfolioCalculator, HoldingRow
│   ├── stock_detail/        # StockDetailPage, CandlestickChart, StockDetailCubit
│   └── watchlist/           # Watchlist tab, BLoC, Hive datasource, sheets
└── routes/                  # GoRouter configuration & route constants
```
