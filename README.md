# FakeShop - Flutter E-Commerce Application

A modern, responsive e-commerce mobile application built with Flutter, utilizing a feature-first (domain-driven) architecture and integrating with the [FakeStore API](https://fakestoreapi.com/).

---

## Features

- **Authentication**
  - Secure login flow with demo credentials.
  - JWT token storage and session persistence using `SharedPreferences`.
  - Structured request/response data contracts (`LoginRequestModel`, `LoginResponseModel`).

- **Products and Catalog**
  - Category-based product filtering (Electronics, Jewelry, Men's and Women's Clothing).
  - Search functionality with real-time query filtering.
  - Rich product details with image preview, rating indicators, color/size selectors, and quantity adjusters.

- **Wishlist**
  - Save and manage favorite products locally.
  - Quick add-to-cart directly from the wishlist.

- **Cart and Checkout**
  - Real-time cart calculation (subtotal, tax, discounts, and total).
  - Step-by-step checkout process with delivery address, shipping method, and payment method selection.
  - Order confirmation and order history tracking.

- **User Profile**
  - Profile overview with user information and settings.
  - Direct access to order history and account management.

---

## Architecture and Project Structure

The project follows a **Feature-First (Modular Domain) Architecture**, where each business capability is self-contained with its own data models and presentation layers:

```
lib/
├── core/                                # Global constants and app exports
│   └── app_export.dart
├── features/                            # Domain-driven feature modules
│   ├── auth/
│   │   ├── data/
│   │   │   └── models/                  # LoginRequestModel, LoginResponseModel
│   │   └── presentation/
│   │       └── login_screen/
│   ├── products/
│   │   ├── data/
│   │   │   └── models/                  # ProductModel, RatingModel
│   │   └── presentation/
│   │       ├── products_listing_screen/
│   │       ├── product_detail_screen/
│   │       ├── search_screen/
│   │       └── wishlist_screen/
│   ├── carts/
│   │   ├── data/
│   │   │   └── models/                  # CartModel, CartItemModel
│   │   └── presentation/
│   │       ├── cart_screen/
│   │       ├── checkout_screen/
│   │       └── order_history_screen/
│   └── users/
│       ├── data/
│       │   └── models/                  # UserModel, NameModel, AddressModel
│       └── presentation/
│           └── profile_screen/
├── routes/                              # Centralized GoRouter routing
│   └── app_routes.dart
├── theme/                               # Design tokens, typography and theme data
│   └── app_theme.dart
├── widgets/                             # Global reusable widgets
│   ├── app_navigation.dart
│   ├── app_scaffold.dart
│   ├── custom_error_widget.dart
│   ├── custom_icon_widget.dart
│   ├── custom_image_widget.dart
│   ├── empty_state_widget.dart
│   ├── loading_skeleton_widget.dart
│   └── status_badge_widget.dart
└── main.dart                            # Application entry point
```

---

## Tech Stack and Dependencies

- **Framework**: [Flutter](https://flutter.dev/) (SDK ^3.9.0)
- **State Management**: [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) - Reactive, compile-safe state management across the application
- **Routing**: [`go_router`](https://pub.dev/packages/go_router) - Declarative routing with `StatefulShellRoute` tab management
- **Networking**: [`dio`](https://pub.dev/packages/dio) - HTTP client for REST API communication
- **Responsive Layout**: [`sizer`](https://pub.dev/packages/sizer) - Responsive UI scaling across screen dimensions
- **Local Storage**: [`shared_preferences`](https://pub.dev/packages/shared_preferences) - Persistent caching for auth tokens, cart items, theme mode, and wishlist
- **Typography and Icons**: [`google_fonts`](https://pub.dev/packages/google_fonts), [`flutter_svg`](https://pub.dev/packages/flutter_svg)
- **Image Caching**: [`cached_network_image`](https://pub.dev/packages/cached_network_image)

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.9.0 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / VS Code with Flutter extensions
- An active Android/iOS emulator, connected physical device, or Chrome browser

### Installation and Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/bella-247/INSA-Flutter-Fakeshop-Assignment.git
   cd flutter_assignment
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Analyze codebase for lint checks:**
   ```bash
   flutter analyze
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## Git Branching Strategy

This repository adheres to a clean, progressive branch hierarchy:

- `setup/initial-project` - Initial Flutter project scaffold and configurations.
- `setup/app-foundation-and-theme` - Design tokens, themes, global widgets, and routing.
- `feat/data-models` - Request, response, and entity models for all feature domains.
- `feat/auth-login` - Authentication UI and login state management.
- `feat/products-catalog` - Product listing, search, wishlist, and details.
- `feat/cart-and-checkout` - Cart management, checkout pipeline, and order history.
- `feat/user-profile` - Profile screen and user settings.
