import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/simple_user.dart';

/// Hive-based local cache service for user data
class UserCacheService {
  static const String _boxName = 'users_cache';
  static const String _timestampKey = 'cache_timestamp';
  static const Duration _cacheExpiry = Duration(hours: 1);

  static Box<SimpleUser>? _userBox;
  static Box<String>? _metaBox;

  /// Initialize the cache boxes
  static Future<void> _initializeBoxes() async {
    if (_userBox == null || _metaBox == null) {
      _userBox = await Hive.openBox<SimpleUser>(_boxName);
      _metaBox = await Hive.openBox<String>('${_boxName}_meta');
    }
  }

  /// Save users to local cache
  static Future<void> saveUsers(List<SimpleUser> users) async {
    try {
      await _initializeBoxes();

      // Clear existing users
      await _userBox!.clear();

      // Save users with their ID as key for easy access
      for (final user in users) {
        await _userBox!.put(user.id, user);
      }

      // Save timestamp
      await _metaBox!.put(
        _timestampKey,
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      debugPrint('Error saving users to Hive cache: $e');
    }
  }

  /// Load users from local cache
  static Future<List<SimpleUser>?> loadUsers() async {
    try {
      await _initializeBoxes();

      // Check if cache exists and is valid
      final timestampString = _metaBox!.get(_timestampKey);
      if (timestampString == null) {
        return null;
      }

      final timestamp = int.parse(timestampString);
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

      if (DateTime.now().difference(cacheTime) > _cacheExpiry) {
        await clearCache();
        return null;
      }

      // Get all users from the box
      final users = _userBox!.values.toList();

      return users;
    } catch (e) {
      debugPrint('Error loading users from Hive cache: $e');
      return null;
    }
  }

  /// Check if cache exists and is valid
  static Future<bool> hasValidCache() async {
    try {
      await _initializeBoxes();

      final timestampString = _metaBox!.get(_timestampKey);
      if (timestampString == null) return false;

      final timestamp = int.parse(timestampString);
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

      return DateTime.now().difference(cacheTime) <= _cacheExpiry;
    } catch (e) {
      debugPrint('Error checking cache validity: $e');
      return false;
    }
  }

  /// Clear the cache
  static Future<void> clearCache() async {
    try {
      await _initializeBoxes();

      await _userBox!.clear();
      await _metaBox!.clear();
    } catch (e) {
      debugPrint('Error clearing Hive cache: $e');
    }
  }

  /// Get cache age
  static Future<Duration?> getCacheAge() async {
    try {
      await _initializeBoxes();

      final timestampString = _metaBox!.get(_timestampKey);
      if (timestampString == null) return null;

      final timestamp = int.parse(timestampString);
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

      return DateTime.now().difference(cacheTime);
    } catch (e) {
      debugPrint('Error getting cache age: $e');
      return null;
    }
  }

  /// Get a specific user by ID
  static Future<SimpleUser?> getUserById(int id) async {
    try {
      await _initializeBoxes();
      return _userBox!.get(id);
    } catch (e) {
      debugPrint('Error getting user by ID: $e');
      return null;
    }
  }

  /// Search users by name or email
  static Future<List<SimpleUser>> searchUsers(String query) async {
    try {
      await _initializeBoxes();

      if (query.isEmpty) {
        return _userBox!.values.toList();
      }

      final lowercaseQuery = query.toLowerCase();
      return _userBox!.values.where((user) {
        return user.name.toLowerCase().contains(lowercaseQuery) ||
            user.email.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }

  /// Get cache statistics
  static Future<Map<String, dynamic>> getCacheStats() async {
    try {
      await _initializeBoxes();

      final userCount = _userBox!.length;
      final cacheAge = await getCacheAge();

      return {
        'userCount': userCount,
        'cacheAge': cacheAge?.inMinutes ?? 0,
        'isValid': await hasValidCache(),
        'boxSize': _userBox!.length,
      };
    } catch (e) {
      debugPrint('Error getting cache stats: $e');
      return {};
    }
  }

  /// Close the boxes (call this when app is closing)
  static Future<void> closeBoxes() async {
    try {
      await _userBox?.close();
      await _metaBox?.close();
      _userBox = null;
      _metaBox = null;
    } catch (e) {
      debugPrint('Error closing Hive boxes: $e');
    }
  }
}
