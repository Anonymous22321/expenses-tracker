# Expenses Tracker

A clean, offline-first personal finance and expense tracking mobile application built with **Flutter**, strictly following **MVVM (Model-View-ViewModel)** architecture and **GetX** for state management, dependency injection, and routing.

## Features

* **Expense Management:** Add new expenses with title, amount, and category, or swipe left to delete existing entries with an instant **Undo** action.
* **Monthly Budget Tracking:** Set and update a monthly budget with real-time calculation of total spent and remaining balance.
* **Automatic Monthly Archiving:** Automatically rolls over to a fresh month when a new calendar month begins while preserving past months' history and budget snapshots.
* **Visual Budget Alerts:** The balance card dynamically shifts color when spending exceeds the set monthly budget.
* **Category Filtering:** Filter transactions effortlessly across categories (*Food, Transport, Shopping, Bills, Entertainment, Other*).
* **Offline Persistence:** All expenses and budget settings are persisted locally on the device using `GetStorage`.


## Tech Stack & Packages

* **Framework:** Flutter (Material 3)
* **Architecture:** MVVM (Model-View-ViewModel)
* **State Management, DI & Navigation:** [`get`](https://pub.dev/packages/get)
* **Local Storage:** [`get_storage`](https://pub.dev/packages/get_storage)
* **Formatting & IDs:** [`intl`](https://pub.dev/packages/intl), [`uuid`](https://pub.dev/packages/uuid)


## Download

> **[Download Masroufi v1.0.0 (Android APK)](https://github.com/Anonymous22321/expenses-tracker/releases/download/v1.0.0/app-release.apk)**  
> *Or view all versions on the [Releases Page](https://github.com/Anonymous22321/expenses-tracker/releases/latest).*


## Project Structure

```text
lib/
├── core/
│   ├── bindings/
│   │   └── app_bindings.dart       # Dependency injection setup
│   └── theme/
│       └── app_theme.dart          # Material 3 theme configuration
├── data/
│   ├── models/
│   │   └── expense_model.dart      # Data model & JSON serialization
│   └── services/
│       └── storage_service.dart    # Local persistence layer (GetxService)
├── view_models/
│   └── expense_view_model.dart     # Business logic & reactive state (GetxController)
├── views/
│   ├── home_view.dart              # Main screen UI
│   └── widgets/
│       ├── add_expense_sheet.dart  # Bottom sheet form for adding expenses
│       ├── balance_card.dart       # Budget & remaining balance summary card
│       └── expense_tile.dart       # Dismissible transaction list item
└── main.dart                       # App entry point & GetStorage initialization