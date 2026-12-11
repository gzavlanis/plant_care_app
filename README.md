<div align="center">

# 🌿 Plant Tracker

**An intelligent, weather-aware plant care companion built with Flutter & Firebase.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Riverpod](https://img.shields.io/badge/State%20Management-Riverpod-00A8E8?style=for-the-badge)](https://riverpod.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-4CAF50?style=for-the-badge)](LICENSE)

*Smart watering schedules tailored to each pot's microclimate, real-time local weather, and seamless cloud synchronization across devices.*

</div>

---

## ✨ Overview

Most plant care apps rely on rigid, static reminders (e.g., *"water every 4 days"*) that ignore real-world conditions. **Plant Tracker** calculates dynamic watering intervals by combining **live local weather data** with each plant's specific **microclimate parameters**—such as pot material, soil drainage, and indoor/sheltered vs. exposed placement.

Designed with a **guest-first architecture**, users can start tracking their plants immediately with zero friction and seamlessly upgrade to a permanent cloud-synced account at any time without losing a single record.

---

## 🚀 Key Features

### 🌦️ Weather-Adaptive & Microclimate Watering Engine
* **Dynamic Interval Calculation:** Automatically adjusts watering schedules based on local temperature, humidity, and weather conditions.
* **Pot & Substrate Awareness:** Accounts for evaporation differences across pot materials (e.g., breathable terracotta vs. moisture-retaining plastic) and soil mixes.
* **Exposure & Shelter Tracking:** Distinguishes between exposed outdoor plants and sheltered/indoor plants to reflect real moisture loss.

### 📅 Interactive Care Calendar & Smart Reminders
* **Synchronized Calendar View:** Visualizes upcoming, due, and overdue watering tasks across your entire collection in a clean monthly/daily overview.
* **Background Notifications:** Reliable local notifications remind you when plants need attention, even when the app is closed.
* **One-Tap Watering Logs:** Record watering events and view care history per plant.

### ☁️ Guest-First Architecture & Seamless Cloud Sync
* **Instant Onboarding:** Starts immediately in an anonymous session so you can add plants right away.
* **Frictionless Account Upgrade:** Link your guest data to an **Email/Password** or **Google** account (`Google Sign-In`) with automatic local-to-cloud merging.
* **Full Account Management:** Update display names, upload custom profile avatars (or use your Google profile picture), change passwords, and permanently delete your account and cloud data directly in-app.

### 🌍 Multi-Platform & Localized Experience
* **Cross-Platform UI:** Responsive layouts engineered for mobile (**Android**, **iOS**) as well as wide screens (**Web**, **macOS**).
* **Multi-Language Support (`l10n`):** Built-in localization supporting **English**, **Greek (Ελληνικά)**, **French**, **German**, **Italian**, and **Spanish**.
* **Light & Dark Mode:** Adaptive Material Design interface with full dark theme support.

---

## 🛠️ Tech Stack & Architecture

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter (Dart) |
| **State Management** | Flutter Riverpod (`Provider`, `StateNotifier`, `StreamProvider`) |
| **Authentication** | Firebase Auth (Anonymous, Email/Password, Google Sign-In) |
| **Database & Sync** | Cloud Firestore (Real-time offline-capable sync) |
| **Weather Integration** | Real-time weather service & location providers |
| **Notifications** | Local scheduled background notifications |
| **Localization** | Flutter `gen-l10n` (`.arb` translation files) |
| **Media & Avatars** | `image_picker` with client-side image compression (`ImageHelper`) |

---

## 📂 Project Structure

```text
lib/
├── controllers/        # Riverpod providers & business logic (AuthService, weather, plants)
├── l10n/               # Localization .arb files & generated AppLocalizations
├── models/             # Data models (Plant, microclimate parameters, care logs)
├── screens/            # Responsive UI screens (Home, Calendar, Plant Details, Auth, Account)
├── services/           # External integrations (weather API, local notifications)
├── utils/              # Helpers (image compression/encoding, date utilities)
└── main.dart           # App entry point, Firebase initialization & theme setup
```

---

## ⚙️ Getting Started

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or higher)
* Dart SDK (included with Flutter)
* A [Firebase Project](https://console.firebase.google.com/) with **Authentication** (Anonymous, Email/Password, Google) and **Cloud Firestore** enabled

### Installation

1. **Clone the repository**
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/<your-repo-name>.git
   cd <your-repo-name>
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
    * Install the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup) and generate your platform configuration:
      ```bash
      flutterfire configure
      ```
    * Add your Android **SHA-1** certificate fingerprints (debug & release) in the **Firebase Console** under *Project Settings → Your Apps* to enable **Google Sign-In**.

4. **Generate localization files**
   ```bash
   flutter gen-l10n
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📦 Building for Release (Android)

To generate optimized, architecture-specific release APKs (~20 MB per ABI) or a Google Play App Bundle:

```bash
# Split APKs per CPU architecture (recommended for direct device installation)
flutter build apk --release --split-per-abi

# Android App Bundle (recommended for Google Play Store)
flutter build appbundle --release
```

---

## 🗺️ Roadmap

* [ ] 📸 **Growth Photo Timeline:** Monthly photo logs per plant to track visual progress over time.
* [ ] 🏖️ **Vacation Mode (Plant Sitter Card):** Shareable care summary filtered by absence dates for friends or family watering your plants.
* [ ] ❄️ **Seasonal Dormancy Rules:** Automatic schedule adjustments for summer-dormant bulbs and winter-dormant perennials.
* [ ] 🪴 **Zone Grouping & Bulk Actions:** Group plants by balcony/room and log watering or rain delays in bulk.

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to open an issue or submit a pull request.

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.