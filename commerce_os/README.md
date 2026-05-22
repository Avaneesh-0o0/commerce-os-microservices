# Commerce OS

**Author**: Avaneesh Malviya

Commerce OS is a premium, cyberpunk-themed B2B eCommerce management dashboard and mobile application. Built using modern Flutter best practices, it provides a cinematic, responsive, and robust interface for managing a complex microservices backend.

## 🚀 Tech Stack & Architecture

- **Framework**: Flutter
- **State Management**: Riverpod (`flutter_riverpod`)
- **Navigation/Routing**: GoRouter
- **Networking**: Dio (for robust API consumption)
- **Local Storage**: `flutter_secure_storage` (for JWT & refresh tokens)
- **Architecture**: Domain-Driven Design (DDD) & Clean Architecture
  - `lib/core/` - Global themes, routing, networking, exceptions, and security.
  - `lib/features/` - Domain modules (Auth, Home, Products, Cart, Splash). Each feature contains `domain/`, `presentation/`, and `data/` layers.
  - `lib/shared/` - Reusable UI widgets and design system components (e.g., CyberButton, GlassCard, NeonInputField).

## 🎨 Design Philosophy

The application features a "cyberpunk-minimalist" design language:
- **Deep Dark Theme**: Employs deep blacks and off-black grays for extreme contrast.
- **Neon Accents**: Vibrant Cyan and Purple highlights.
- **Glassmorphism**: Blurred, semi-transparent layers providing depth.
- **Fluid Animations**: High-performance entry, hover, and interaction animations using `flutter_animate`.

## 📍 Routing & Navigation

The application uses `GoRouter` for deep-linking and seamless navigation. The available routes are defined in `lib/core/router/app_router.dart`:

- `/` (Splash) - `SplashScreen` (Initial route for loading logic)
- `/login` (Login) - `LoginScreen` (Authentication and token generation)
- `/register` (Register) - `RegisterScreen` (User onboarding)
- `/home` (Home) - `HomeScreen` (Main dashboard showing stats, activity, and quick actions)
- `/products` (Products) - `ProductListScreen` (Inventory browsing)
- `/products/:id` (Product Details) - `ProductDetailScreen` (Specific product view)
- `/cart` (Cart) - `CartScreen` (Order management)
- `/profile` (Profile) - Profile management

*Note: Access to protected routes (Home, Products, Cart, Profile) is protected via a GoRouter redirect guard based on the `AuthStatus`.*

## ⚙️ Backend Integration

Commerce OS interfaces with a robust backend infrastructure (already developed):
- **Microservices Architecture**: Distributed services for different domain models.
- **Kafka**: Message brokering and event-driven data flows.
- **Keycloak**: IAM (Identity and Access Management) provider for JWT authentication, handling role-based access control.

## 🛠 Setup & Run

1. **Prerequisites**: Flutter SDK (v3.19+ recommended).
2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run Application**:
   ```bash
   flutter run
   ```

*Ensure your backend services (API Gateway, Keycloak, etc.) are running and the `ApiConstants.baseUrl` is pointed to the correct host before attempting authentication.*
