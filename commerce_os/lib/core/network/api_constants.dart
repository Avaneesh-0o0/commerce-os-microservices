/// CommerceOS — API Constants
///
/// Centralized API configuration. All endpoint paths live here.
class ApiConstants {
  ApiConstants._();

  // ── Base URL ──
  // For Android Emulator pointing to host machine
  static const String baseUrl = 'http://10.0.2.2:8080';

  // ── Timeouts ──
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // ── Auth Endpoints ──
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String refreshToken = '/api/auth/refresh';

  // ── Product Endpoints ──
  static const String products = '/api/products';
  static const String productById = '/api/products/'; // + id
  static const String categories = '/api/products/categories';

  // ── Cart Endpoints ──
  static const String cart = '/api/cart';
  static const String cartItems = '/api/cart/items';

  // ── Order Endpoints ──
  static const String orders = '/api/orders';
  static const String orderById = '/api/orders/'; // + id

  // ── User Endpoints ──
  static const String userProfile = '/api/users/profile';
  static const String users = '/api/users';

  // ── Notification / WebSocket ──
  static const String wsEndpoint = 'ws://10.0.2.2:8080/ws/notifications';

  // ── Admin Endpoints ──
  static const String adminAnalytics = '/api/admin/analytics';
  static const String serviceHealth = '/api/admin/health';
}
