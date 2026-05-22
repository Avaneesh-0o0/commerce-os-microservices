/// CommerceOS — Global Providers
///
/// Centralized Riverpod providers for cross-cutting concerns:
/// - Secure storage
/// - API client
/// - Auth state
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';

/// Secure storage provider — singleton.
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// API client provider — depends on secure storage for token injection.
final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return ApiClient(storage: storage);
});

/// Auth state — tracks whether user is authenticated.
enum AuthStatus { unknown, authenticated, unauthenticated }

final authStatusProvider = StateProvider<AuthStatus>((ref) {
  return AuthStatus.unknown;
});

/// Current user role (user / admin).
final userRoleProvider = StateProvider<String?>((ref) => null);
