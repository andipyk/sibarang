import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/database/app_database.dart' hide User;
import '../../data/datasources/remote/mock_api_client.dart';
import '../../core/utils/logger.dart';
import '../../core/errors/error_extensions.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Providers
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must override sharedPreferencesProvider');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final mockApiClientProvider = Provider<MockApiClient>((ref) {
  return MockApiClient();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(mockApiClientProvider),
    ref.read(appDatabaseProvider),
    ref.read(sharedPreferencesProvider),
  );
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      logger.debug('Loading current user', tag: 'AUTH_PROVIDER');
      final user = await _repository.getCurrentUser();
      state = AsyncValue.data(user);
      logger.debug('Current user loaded: ${user?.email ?? 'null'}', tag: 'AUTH_PROVIDER');
    } catch (e, stack) {
      final errorMsg = e is Exception ? e.getUserMessage() : e.toString();
      logger.error('Failed to load current user: $errorMsg', 
          tag: 'AUTH_PROVIDER', stackTrace: stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      logger.info('Login attempt', tag: 'AUTH_PROVIDER');
      final user = await _repository.login(email, password);
      state = AsyncValue.data(user);
      logger.info('Login successful', tag: 'AUTH_PROVIDER');
    } catch (e, stack) {
      final errorMsg = e is Exception ? e.getUserMessage() : e.toString();
      logger.error('Login failed: $errorMsg', 
          tag: 'AUTH_PROVIDER', stackTrace: stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> register(String email, String password, String name) async {
    state = const AsyncValue.loading();
    try {
      logger.info('Registration attempt', tag: 'AUTH_PROVIDER');
      final user = await _repository.register(email, password, name);
      state = AsyncValue.data(user);
      logger.info('Registration successful', tag: 'AUTH_PROVIDER');
    } catch (e, stack) {
      final errorMsg = e is Exception ? e.getUserMessage() : e.toString();
      logger.error('Registration failed: $errorMsg', 
          tag: 'AUTH_PROVIDER', stackTrace: stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> logout() async {
    try {
      logger.info('Logout', tag: 'AUTH_PROVIDER');
      await _repository.logout();
      state = const AsyncValue.data(null);
      logger.info('Logout successful', tag: 'AUTH_PROVIDER');
    } catch (e, stack) {
      final errorMsg = e is Exception ? e.getUserMessage() : e.toString();
      logger.error('Logout error: $errorMsg', 
          tag: 'AUTH_PROVIDER', stackTrace: stack);
      // Still set state to null even if logout fails
      state = const AsyncValue.data(null);
    }
  }
}

