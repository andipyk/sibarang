import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';
import '../../core/models/user.dart';
import '../datasources/remote/mock_api_client.dart';
import '../../core/database/app_database.dart' hide User;
import '../../core/errors/app_exceptions.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/validators.dart';

class AuthRepository {
  final MockApiClient _apiClient;
  final AppDatabase _db;
  final SharedPreferences _prefs;

  AuthRepository(
    this._apiClient,
    this._db,
    this._prefs,
  );

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';

  /// Login user with email and password
  /// 
  /// Throws [ValidationException] if input is invalid
  /// Throws [AuthenticationException] if credentials are invalid
  /// Throws [NetworkException] if network error occurs
  /// Throws [DatabaseException] if database error occurs
  Future<User> login(String email, String password) async {
    // Validate input
    final emailError = Validators.email(email);
    if (emailError != null) {
      logger.warning('Login validation failed: $emailError', tag: 'AUTH');
      throw ValidationException(message: emailError, field: 'email');
    }
    
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      logger.warning('Login validation failed: $passwordError', tag: 'AUTH');
      throw ValidationException(message: passwordError, field: 'password');
    }
    
    try {
      logger.info('Attempting login for: $email', tag: 'AUTH');
      final response = await _apiClient.login(email, password);
      
      if (response['success'] == true) {
        final userData = response['data']['user'] as Map<String, dynamic>;
        final token = response['data']['token'] as String;
        
        final user = User.fromJson(userData);
        
        try {
          // Save to local database
          await _db.into(_db.users).insert(UsersCompanion(
            id: Value(user.id),
            email: Value(user.email),
            name: Value(user.name),
            role: Value(user.role.name),
            phoneNumber: Value(user.phoneNumber),
            createdAt: Value(user.createdAt),
            updatedAt: Value(user.updatedAt),
          ));
          
          // Save token and user id
          await _prefs.setString(_tokenKey, token);
          await _prefs.setString(_userIdKey, user.id);
          
          logger.info('Login successful for: $email', tag: 'AUTH');
          return user;
        } catch (e, stackTrace) {
          logger.error('Failed to save user to database', tag: 'AUTH', stackTrace: stackTrace);
          throw DatabaseException.fromError(e, stackTrace);
        }
      } else {
        logger.warning('Login failed: Invalid credentials', tag: 'AUTH');
        throw AuthenticationException.invalidCredentials();
      }
    } on AuthenticationException {
      rethrow;
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Login error: $e', tag: 'AUTH', stackTrace: stackTrace);
      
      if (e.toString().contains('SocketException') || 
          e.toString().contains('TimeoutException')) {
        throw NetworkException.fromError(e, stackTrace);
      }
      
      throw AuthenticationException(
        message: 'Gagal melakukan login. Silakan coba lagi.',
        originalError: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Register new user
  /// 
  /// Throws [ValidationException] if input is invalid
  /// Throws [NetworkException] if network error occurs
  /// Throws [DatabaseException] if database error occurs
  Future<User> register(String email, String password, String name) async {
    // Validate input
    final emailError = Validators.email(email);
    if (emailError != null) {
      logger.warning('Registration validation failed: $emailError', tag: 'AUTH');
      throw ValidationException(message: emailError, field: 'email');
    }
    
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      logger.warning('Registration validation failed: $passwordError', tag: 'AUTH');
      throw ValidationException(message: passwordError, field: 'password');
    }
    
    final nameError = Validators.name(name);
    if (nameError != null) {
      logger.warning('Registration validation failed: $nameError', tag: 'AUTH');
      throw ValidationException(message: nameError, field: 'name');
    }
    
    try {
      logger.info('Attempting registration for: $email', tag: 'AUTH');
      final response = await _apiClient.register(email, password, name);
      
      if (response['success'] == true) {
        final userData = response['data']['user'] as Map<String, dynamic>;
        final token = response['data']['token'] as String;
        
        final user = User.fromJson(userData);
        
        try {
          // Save to local database
          await _db.into(_db.users).insert(UsersCompanion(
            id: Value(user.id),
            email: Value(user.email),
            name: Value(user.name),
            role: Value(user.role.name),
            phoneNumber: Value(user.phoneNumber),
            createdAt: Value(user.createdAt),
            updatedAt: Value(user.updatedAt),
          ));
          
          // Save token and user id
          await _prefs.setString(_tokenKey, token);
          await _prefs.setString(_userIdKey, user.id);
          
          logger.info('Registration successful for: $email', tag: 'AUTH');
          return user;
        } catch (e, stackTrace) {
          logger.error('Failed to save user to database', tag: 'AUTH', stackTrace: stackTrace);
          throw DatabaseException.fromError(e, stackTrace);
        }
      } else {
        logger.warning('Registration failed: ${response['message'] ?? 'Unknown error'}', tag: 'AUTH');
        final errorMessage = response['message'] as String?;
        throw AuthenticationException(
          message: errorMessage ?? 'Gagal melakukan registrasi. Silakan coba lagi.',
        );
      }
    } on AuthenticationException {
      rethrow;
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Registration error: $e', tag: 'AUTH', stackTrace: stackTrace);
      
      if (e.toString().contains('SocketException') || 
          e.toString().contains('TimeoutException')) {
        throw NetworkException.fromError(e, stackTrace);
      }
      
      throw AuthenticationException(
        message: 'Gagal melakukan registrasi. Silakan coba lagi.',
        originalError: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Logout current user
  Future<void> logout() async {
    try {
      logger.info('Logging out user', tag: 'AUTH');
      await _prefs.remove(_tokenKey);
      await _prefs.remove(_userIdKey);
      logger.info('Logout successful', tag: 'AUTH');
    } catch (e, stackTrace) {
      logger.error('Logout error: $e', tag: 'AUTH', stackTrace: stackTrace);
      // Don't throw error on logout failure
    }
  }

  /// Get current logged in user
  /// 
  /// Returns null if no user is logged in
  /// Throws [DatabaseException] if database error occurs
  Future<User?> getCurrentUser() async {
    try {
      final userId = _prefs.getString(_userIdKey);
      if (userId == null) {
        logger.debug('No user ID found in preferences', tag: 'AUTH');
        return null;
      }

      final userData = await (_db.select(_db.users)
            ..where((u) => u.id.equals(userId)))
          .getSingleOrNull();

      if (userData == null) {
        logger.debug('User not found in database: $userId', tag: 'AUTH');
        return null;
      }

      return User(
        id: userData.id,
        email: userData.email,
        name: userData.name,
        role: UserRole.values.firstWhere(
          (r) => r.name == userData.role,
          orElse: () => UserRole.staff,
        ),
        phoneNumber: userData.phoneNumber,
        createdAt: userData.createdAt,
        updatedAt: userData.updatedAt,
      );
    } catch (e, stackTrace) {
      logger.error('Failed to get current user: $e', tag: 'AUTH', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  bool isLoggedIn() {
    return _prefs.getString(_tokenKey) != null;
  }
}

