# DSB Seals - Warehouse Management Application

[![Flutter](https://img.shields.io/badge/Flutter-3.8%2B-blue)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.8.1%2B-0175C2)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](#license)

## Project Overview

DSB Seals is a comprehensive Flutter-based warehouse management application designed for enterprise-level product and order management. The app enables authenticated warehouse employees to browse a centralized product catalog organized by categories and subcategories, manage shopping carts with real-time quantity adjustments, place orders, and track order history. Built with a focus on reliability, offline resilience, and intuitive UX, the application integrates with a remote backend API while maintaining secure token-based authentication and sophisticated error recovery mechanisms.

---

## Technical Highlights

### 1. **Advanced Dio HTTP Client with Interceptor Architecture**
Implemented a custom `ApiClient` wrapper around Dio that manages authentication headers, handles token expiry, and implements comprehensive error recovery:
- Automatic 401 Unauthorized detection triggers immediate logout and secure storage cleanup
- Custom `InterceptorsWrapper` for lifecycle management (onRequest, onResponse, onError)
- Request/response logging for debugging
- Increased timeouts (15s) to handle cold-start delays on slow networks
- Bearer token authentication with fallback query parameter support for legacy endpoints

### 2. **Sophisticated Authentication & Secure Token Management**
Built a stateful authentication flow using `flutter_secure_storage` with automatic token restoration:
- Tokens securely persisted to device keychain/keystore during login
- Automatic token restoration on app launch before navigation
- 3-second splash screen delay ensures UI stability during token restoration
- Exponential retry logic (3 attempts, 500ms delays) for transient connection failures
- Stream-based `AuthNotifier` allows Go Router to subscribe to auth state changes for reactive route protection

### 3. **Complex State Management with Riverpod v3**
Implemented a multi-layer state management architecture leveraging Riverpod's providers:
- `FutureProvider` for async API calls (products, orders, categories)
- `StateProvider` for UI state (search query, pending cart quantities)
- `NotifierProvider` for stateful auth management with custom lifecycle
- `FutureProvider.family` for parameterized API calls (search by query, filter by category)
- `.autoDispose` modifiers to prevent memory leaks from unused cached data
- Manual listener subscriptions to keep TextEditingControllers in sync with providers

### 4. **Robust Error Handling & Network Resilience**
Engineered comprehensive error recovery mechanisms:
- Custom `ApiException` wrapper class for standardized error propagation
- Distinction between transient errors (retry) vs. permanent failures (fail fast)
- Backend error detection on cold-start connections (handling string error responses like "2")
- Network connectivity monitoring with contextual "No Internet" dialog management
- Graceful timeout handling that differentiates from true connectivity loss
- Fallback mechanisms for legacy API endpoints that expect tokens in request body

### 5. **Product Search & Client-Side Filtering**
Implemented efficient in-memory search with lazy API fetching:
- `ProductSearchNotifier` manages search query state
- `productsSearchProvider` fetches all products once then filters locally
- Debounced search to avoid unnecessary network requests
- Empty query early return prevents pointless API calls
- Multi-field search (product name, code, slug)

### 6. **Clean Architecture with Separation of Concerns**
Structured codebase following Clean Architecture principles:
- **core/** - Low-level utilities (API client, constants, secure storage)
- **data/** - API services and data mapping (ProductsApiService, OrdersApiService, etc.)
- **domain/** - Business models (Product, Order, CartItem, Category) with JSON deserialization
- **presentation/** - UI layer (screens, widgets, providers, routing, themes)
- Unidirectional dependency flow: presentation → domain ← data

---

## Architecture

### Folder Structure

```
lib/
├── core/
│   └── api/
│       ├── api_client.dart       # Dio HTTP client with interceptors
│       └── api_constants.dart    # Base URLs and endpoints
├── data/
│   └── services/
│       ├── products_api_service.dart
│       ├── orders_api_service.dart
│       ├── cart_api_service.dart
│       ├── categories_api_service.dart
│       └── subcategories_api_service.dart
├── domain/
│   └── models/
│       ├── product.dart
│       ├── order.dart
│       ├── cart_item.dart
│       ├── category.dart
│       └── subcategory.dart
└── presentation/
    ├── screens/
    │   ├── splash_screen.dart
    │   ├── login_screen.dart
    │   ├── home_shell.dart       # Bottom nav shell
    │   ├── home_screen.dart      # Products listing with search
    │   ├── product_detail_screen.dart
    │   ├── categories_screen.dart
    │   ├── cart_screen.dart
    │   ├── orders_screen.dart
    │   ├── order_detail_screen.dart
    │   ├── account_screen.dart
    │   └── profile_screen.dart
    ├── providers/
    │   ├── auth_provider.dart
    │   ├── network_providers.dart
    │   ├── products_provider.dart
    │   ├── cart_provider.dart
    │   ├── orders_provider.dart
    │   ├── categories_provider.dart
    │   └── product_search_provider.dart
    ├── router/
    │   └── app_router.dart       # Go Router configuration
    ├── themes/
    │   └── app_theme.dart        # Material Design theme (DSB orange)
    ├── widgets/
    │   ├── product_tile.dart
    │   └── no_internet_dialog.dart
    └── utils/
        └── no_internet_dialog_manager.dart
```

### Architectural Pattern: Clean Architecture + Riverpod

This project implements **Clean Architecture** with reactive state management via **Riverpod**:

- **Dependency Injection**: Riverpod providers serve as IoC containers for services and state
- **Separation of Concerns**: Clear boundaries between API logic (data), business models (domain), and UI (presentation)
- **Reactive Data Flow**: Changes in provider state automatically trigger UI rebuilds
- **Provider Composition**: Higher-level providers depend on lower-level providers (e.g., `cartProvider` depends on `apiClientProvider`)
- **Testability**: Services can be mocked by overriding providers in tests

---

## Tech Stack

| Technology | Purpose | Notes |
|---|---|---|
| **Flutter** | Cross-platform mobile UI framework | Version 3.8.1+; supports iOS, Android, Web, Linux, macOS, Windows |
| **Dart** | Programming language | Version 3.8.1+; strongly-typed, null-safe |
| **Riverpod** | State management & dependency injection | v3.0+; functional, reactive, testable |
| **Dio** | HTTP client library | v5.9+; excellent interceptor support, timeout configuration |
| **Go Router** | Navigation & deep linking | v17.0+; declarative routing, ShellRoute for bottom nav |
| **Flutter Secure Storage** | Secure token persistence | v9.2+; uses Keychain (iOS) and Keystore (Android) |
| **Flutter Animate** | Animation library | v4.5+; implicit animations |
| **Image Picker** | Photo/gallery selection | v1.1+; for future user profile images |
| **URL Launcher** | External link handling | v6.1+; for support links, privacy policies |
| **Material Design** | UI component library | Built-in to Flutter; semantic color system, responsive layouts |

---

## Getting Started

### Prerequisites

- **Flutter SDK**: 3.8.1 or later
  ```bash
  flutter --version
  ```
- **Dart SDK**: Included with Flutter (3.8.1+)
- **Android Requirements**:
  - Minimum API Level: 21 (Android 5.0)
  - Target API Level: 34 (Android 14)
  - Android Studio or equivalent build tools
- **iOS Requirements**:
  - Minimum iOS Version: 12.0
  - Xcode 14+ (macOS 12+)
  - CocoaPods for dependency management

### Clone & Setup

```bash
# Clone the repository
git clone https://github.com/your-username/dsb-seals.git
cd dsb-seals

# Install dependencies
flutter pub get

# Generate code (if required by build runners)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app on connected device/emulator
flutter run
```

### Configure Environment

The app requires a backend API base URL. Create/update the configuration in [lib/core/api/api_constants.dart](lib/core/api/api_constants.dart):

```dart
// lib/core/api/api_constants.dart
const apiBaseUrl = 'https://your-backend-domain.com';
const warehouseApiRoot = '/admin-bhagyanagar/api';
```

**Note**: API keys and credentials are not hardcoded. Use environment variables or secure configuration management (Riverpod providers) for sensitive data in production.

### Build & Run

```bash
# Run on default device
flutter run

# Run on specific device
flutter run -d <device-id>

# Run with verbose logging
flutter run -v

# Build release APK (Android)
flutter build apk --release

# Build iOS app
flutter build ios --release
```

---

## Key Challenges Solved

### 1. **Token Expiry & Automatic Logout on 401**
**Problem**: Backend invalidates tokens after inactivity or server-side logout. App must detect expired tokens and force re-authentication without crashing.

**Solution**: Implemented a Dio `InterceptorsWrapper` that detects 401 Unauthorized responses and triggers `authNotifierProvider.logout()`. This:
- Clears the token from secure storage
- Sets auth state to null
- Notifies Go Router, which redirects to login screen
- No manual error handling needed in UI code

### 2. **Cold-Start Connection Timeouts**
**Problem**: First API request after app launch (especially on 3G/slow networks) times out due to device radio warmup. Users perceive this as failure.

**Solution**: 
- Increased Dio timeouts to 15 seconds (default 3s) specifically for login requests
- Login retry logic attempts 3 times with 500ms delays between attempts
- Splash screen displays for minimum 3 seconds during token restoration, giving network time to stabilize
- Distinguished between timeouts (transient) and DNS failures (no internet)

### 3. **Complex Auth Restoration Flow**
**Problem**: App must restore auth token on startup, but Go Router needs to know auth status before rendering routes. Race condition can route to login/home incorrectly.

**Solution**:
- `AuthNotifier.build()` creates a `Completer<void>` for restoration tracking
- Go Router watches `authInitializationProvider` (AsyncValue) to detect loading state
- Redirect function keeps user on splash until auth restoration completes (`if (authInitState.isLoading) return '/splash'`)
- Only after restoration completes does router check login status and navigate accordingly

### 4. **Text Overflow & UI Contrast Issues**
**Problem**: Product names, category titles, and prices overflow card containers. Search field text and placeholder colors had poor contrast on light backgrounds.

**Solution**:
- Used `Flexible` widgets in card children to allow text wrapping
- Set `maxLines: 2` with `overflow: TextOverflow.ellipsis` on product names
- Changed search field text color to `Colors.black87` and placeholder opacity to `0.8`
- Implemented responsive grid layouts (2 columns on phones, 3+ on tablets)
- Standardized image aspect ratios (4:3) using `fit: BoxFit.cover`

### 5. **Product Search Without Network Bloat**
**Problem**: Naive approach would fetch products on every search keystroke, flooding backend with requests.

**Solution**:
- `ProductSearchNotifier` manages local query state
- `productsSearchProvider` checks if query is empty and returns `[]` immediately without API call
- Fetches full product list once, then filters in-memory (fast client-side)
- Search results update reactively as user types

### 6. **Cart State Synchronization**
**Problem**: UI displays temporary quantity changes before API confirms. If API fails, UI state becomes inconsistent.

**Solution**:
- `pendingQuantitiesProvider` maintains optimistic UI updates
- When user changes quantity, UI immediately shows new value
- Simultaneously sends update to API in background
- If API fails, provider invalidation triggers refetch from server, reverting UI to correct state
- User sees instant feedback with eventual consistency from backend

---

## Screens / Features

### Authentication
- **Splash Screen**: Branded intro screen; displays during token restoration (3s minimum)
- **Login Screen**: Email/password form with validation; "Remember me" via secure storage; automatic retry on transient failures

### Main Navigation (Bottom Tab Bar)

1. **Products Screen** (Home)
   - Search bar with real-time filtering (client-side)
   - Horizontal category chips (max 10 visible + "More")
   - Grid of product cards with thumbnails, name, SKU, price
   - Tap card to view product detail
   - Search navigation to dedicated Products/Search screen

2. **Categories Screen**
   - Responsive grid of category cards (2 cols mobile, 3+ tablet)
   - Category image (4:3 aspect), name, item count
   - Tap to view subcategories
   - Subcategory selection filters products by category + subcategory

3. **Cart Screen**
   - List of cart items with product thumbnail, name, SKU, unit price
   - Quantity adjuster (+/- buttons + editable input)
   - Subtotal per item (unit price × quantity)
   - Remove item button with confirmation dialog
   - **Place Order** button → POST to backend → navigates to Orders screen with success toast

4. **Orders Screen**
   - List of past orders with order number, date, status, total amount, item count
   - Status badges (color-coded: pending, shipped, delivered, etc.)
   - Tap order card → Order Detail screen
   - Empty state if no orders

5. **Order Detail Screen**
   - Full order information:
     - Shipping/Billing addresses
     - Itemized list (product name, SKU, unit price, quantity, line total)
     - Tax, shipping cost, discount, grand total
     - Order timeline / status progress
   - Back button returns to Orders list

6. **Account Screen**
   - **Profile**: Opens modal bottom sheet with user details
   - **Order History**: Link to Orders screen
   - **Recently Viewed**: Placeholder for future implementation
   - **Logout**: Button with confirmation dialog; clears token and returns to login

7. **Profile Screen**
   - User name, email, phone
   - Edit profile button (future enhancement)
   - Avatar display

---

## Code Quality & Standards

- **Lint Configuration**: `flutter_lints` (recommended set) in [analysis_options.yaml](analysis_options.yaml)
- **Naming Conventions**: camelCase for variables/methods, PascalCase for classes
- **Comments**: Extensive inline documentation for complex logic (interceptors, auth flow, state management)
- **Error Handling**: Custom exception classes (`ApiException`, `DioException` mapping)
- **Immutability**: Models use `final` fields; `@immutable` where applicable
- **Null Safety**: 100% null-safe codebase; no `late` abuse

---

## Testing

The project is structured for testability:

- **Unit Tests**: API services, providers, and models can be tested in isolation
- **Widget Tests**: Individual screens and components can be rendered and interacted with
- **Integration Tests**: Full login → product browse → cart → order flow can be tested end-to-end

To run tests:
```bash
flutter test
```

---

## Future Enhancements

- [ ] **Offline Sync**: Use Hive or Drift local database to cache products; sync cart/orders when offline
- [ ] **BLE Integration**: Connect to warehouse scanning devices for barcode reading
- [ ] **GPS Tracking**: Background geolocation service for delivery tracking
- [ ] **Analytics**: Firebase Analytics for user behavior tracking
- [ ] **Push Notifications**: Firebase Cloud Messaging for order status updates
- [ ] **Advanced Search**: Full-text search with filters (price range, availability, brand)
- [ ] **Product Reviews**: Rating system and user feedback
- [ ] **Favorites / Wishlist**: Save products for future purchase

---

## File Structure Summary

| Directory | Purpose |
|---|---|
| `android/` | Android-specific configuration (Gradle, signing keys, native plugins) |
| `ios/` | iOS-specific configuration (Xcode project, CocoaPods, native plugins) |
| `lib/` | Dart source code (app logic, UI, state management) |
| `assets/` | Static resources (images, logos, fonts) |
| `test/` | Unit and widget tests |
| `pubspec.yaml` | Project manifest and dependency declarations |

---

## Troubleshooting

### Build Errors
```bash
# Clean build artifacts and try again
flutter clean
flutter pub get
flutter run
```

### Dependency Issues
```bash
# Update all dependencies
flutter pub upgrade

# Regenerate lock file
flutter pub get
```

### Emulator Issues (Android)
```bash
# List available emulators
flutter emulators

# Launch specific emulator
flutter emulators launch <emulator_id>
```

---

## Contributing

This is a portfolio project. For inquiries or improvements, contact the developer.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## Contact & Portfolio

**Developer**: [Your Name / GitHub Profile]  
**Project**: DSB Seals - Warehouse Management Application  
**Technologies**: Flutter, Dart, Riverpod, Dio, Firebase (optional)  
**Timeline**: [Project Duration]

For more projects, visit: [Your GitHub Profile / Portfolio Website]
