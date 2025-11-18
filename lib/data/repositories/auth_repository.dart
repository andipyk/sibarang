import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';
import '../../core/models/user.dart';
import '../datasources/remote/mock_api_client.dart';
import '../../core/database/app_database.dart' hide User;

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

  Future<User> login(String email, String password) async {
    try {
      final response = await _apiClient.login(email, password);
      
      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['token'];
        
        final user = User.fromJson(userData);
        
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
        
        return user;
      } else {
        throw Exception('Login failed');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  Future<User> register(String email, String password, String name) async {
    try {
      final response = await _apiClient.register(email, password, name);
      
      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['token'];
        
        final user = User.fromJson(userData);
        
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
        
        return user;
      } else {
        throw Exception('Registration failed');
      }
    } catch (e) {
      throw Exception('Registration error: $e');
    }
  }

  Future<void> logout() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userIdKey);
  }

  Future<User?> getCurrentUser() async {
    final userId = _prefs.getString(_userIdKey);
    if (userId == null) return null;

    final userData = await (_db.select(_db.users)
          ..where((u) => u.id.equals(userId)))
        .getSingleOrNull();

    if (userData == null) return null;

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
  }

  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  bool isLoggedIn() {
    return _prefs.getString(_tokenKey) != null;
  }
}

