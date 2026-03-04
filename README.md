# 🚀 Discover - Premium Flutter Catalog App

Discover is a high-end, mobile catalog application built with **Flutter**. It demonstrates advanced UI/UX principles, smooth animations, and robust state management—all achieved using only the core **Material** library without any external packages.

---

## 📸 App Showcase

### 🌟 Experience & Discovery

|              Onboarding Flow              |       Discover (Light)        |          Discover (Dark)          | Smart Search & Sort |
| :---------------------------------------: | :---------------------------: | :-------------------------------: | :-----------------: |
| ![Onboarding](screenshots/onboarding.png) | ![Home](screenshots/home.png) | ![Filter](screenshots/filter.png) |

### 💎 Product Details & Favorites

|          Product Detail           |            Favorite System            | Hero Transition | Smooth Scrolling |
| :-------------------------------: | :-----------------------------------: | :-------------: | :--------------: |
| ![Detail](screenshots/detail.png) | ![Wishlist](screenshots/wishlist.png) |

### 🛒 Cart & Checkout (End-to-End)

|         Glassmorphism Cart         |            Cart Management             | Form Validation | Order Success |
| :--------------------------------: | :------------------------------------: | :-------------: | :-----------: |
| ![Cart List](screenshots/cart.png) | ![Checkout Form](screenshots/form.png) |

---

## ✨ Key Features

- **💎 Advanced UI/UX:** Built with a modern "Apple-style" minimalist design.
- **🌗 Dynamic Theme Support:** Seamlessly switches between **Light** and **Dark** modes based on system settings.
- **📜 Sliver Architecture:** Implementation of `CustomScrollView` and `SliverAppBar` for a dynamic, disappearing header effect.
- **🍷 Glassmorphism:** A custom-built "frosted glass" bottom navigation bar using `BackdropFilter`.
- **🔍 Smart Filtering & Sorting:**
  - Real-time search functionality.
  - Category-based filtering.
  - Dynamic sorting (Price: Low to High, Price: High to Low, Name: A-Z).
- **🛒 Robust Cart System:**
  - Intelligent item grouping (Quantity management).
  - Swipe-to-delete functionality using `Dismissible`.
  - Real-time total price calculation.
- **❤️ Wishlist System:** A dedicated favorites screen to manage your most-loved devices.
- **📝 Form Validation:** A complete checkout process with real-time field validation (Name, Address, Card details).
- **🎬 Professional Animations:**
  - **Hero Animations:** Smooth transitions for product images between screens.
  - **Custom Page Transitions:** Custom `SlideTransition` for a premium feel.
  - **Micro-interactions:** Elastic-out animated checkout success dialog.

## 🛠️ Built With

- **Language:** Dart
- **Framework:** Flutter (3.x)
- **Packages:** 0 (Pure `material.dart` implementation)
- **Architecture:** Clean Folder Structure (Models, Screens, Widgets)

## 📂 Project Structure

```text
lib/
├── models/
│   ├── product.dart      # Product & Cart models + JSON parsing
│   └── dummy_data.dart   # Simulated API response (Raw JSON)
├── screens/
│   ├── onboarding_screen.dart # User introduction
│   ├── home_screen.dart       # Main discovery & Sliver UI
│   ├── detail_screen.dart     # Product info & Hero transitions
│   ├── cart_screen.dart       # Cart management & Swipe-to-delete
│   ├── favorites_screen.dart  # Wishlist management
│   └── checkout_screen.dart   # Form validation & Order success
└── main.dart             # App entry & Theme configuration
```

🚀 Getting Started
Prerequisites

Flutter SDK (Latest Stable Version)

Android Studio / VS Code

An Android/iOS Emulator or
Physical Device

Installation

Clone the repository:

Bash
git clone [https://github.com/BerrkeUnal/mini_katalog.git](https://github.com/BerrkeUnal/mini_katalog.git)
Navigate to the project folder:

Bash
cd mini_katalog
Get dependencies:
(Note: This project uses no external packages, but this command initializes the environment)

Bash
flutter pub get
Run the app:

Bash
flutter run

Developed by Berke Ünal Third-year Computer Engineering Student at Istinye University
