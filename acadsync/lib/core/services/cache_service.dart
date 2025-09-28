import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import '../models/department_model.dart';
import '../models/section_model.dart';
import '../models/subject_model.dart';
import '../models/schedule_model.dart';
import '../models/substitution_model.dart';
import '../models/request_model.dart';
import '../models/file_model.dart';
import '../models/notification_model.dart';

class CacheService {
  static late Box _cacheBox;
  static late Box _settingsBox;

  // Cache keys
  static const String _departmentsKey = 'departments';
  static const String _sectionsKey = 'sections';
  static const String _subjectsKey = 'subjects';
  static const String _schedulesKey = 'schedules';
  static const String _substitutionsKey = 'substitutions';
  static const String _requestsKey = 'requests';
  static const String _filesKey = 'files';
  static const String _notificationsKey = 'notifications';
  static const String _lastSyncKey = 'last_sync';

  static Future<void> init() async {
    try {
      _cacheBox = Hive.box(AppConstants.cacheBox);
      _settingsBox = Hive.box(AppConstants.settingsBox);
      debugPrint('Cache service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing cache service: $e');
      rethrow;
    }
  }

  // Generic cache methods
  static Future<void> _cacheData<T>(String key, List<T> data) async {
    try {
      final jsonList = data.map((item) {
        if (item is Department) return item.toJson();
        if (item is Section) return item.toJson();
        if (item is Subject) return item.toJson();
        if (item is Schedule) return item.toJson();
        if (item is Substitution) return item.toJson();
        if (item is Request) return item.toJson();
        if (item is FileModel) return item.toJson();
        if (item is NotificationModel) return item.toJson();
        return {};
      }).toList();

      await _cacheBox.put(key, jsonList);
      await _cacheBox.put('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
      debugPrint('Cached ${data.length} items for key: $key');
    } catch (e) {
      debugPrint('Error caching data for key $key: $e');
    }
  }

  static List<T> _getCachedData<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    try {
      final jsonList = _cacheBox.get(key) as List<dynamic>?;
      if (jsonList == null) return [];

      return jsonList
          .cast<Map<String, dynamic>>()
          .map((json) => fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error getting cached data for key $key: $e');
      return [];
    }
  }

  static bool _isCacheValid(String key, {Duration maxAge = const Duration(hours: 1)}) {
    try {
      final timestamp = _cacheBox.get('${key}_timestamp') as int?;
      if (timestamp == null) return false;

      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      return now.difference(cacheTime) < maxAge;
    } catch (e) {
      debugPrint('Error checking cache validity for key $key: $e');
      return false;
    }
  }

  // Department caching
  static Future<void> cacheDepartments(List<Department> departments) async {
    await _cacheData(_departmentsKey, departments);
  }

  static List<Department> getCachedDepartments() {
    return _getCachedData(_departmentsKey, Department.fromJson);
  }

  static bool isDepartmentsCacheValid() {
    return _isCacheValid(_departmentsKey);
  }

  // Section caching
  static Future<void> cacheSections(List<Section> sections) async {
    await _cacheData(_sectionsKey, sections);
  }

  static List<Section> getCachedSections() {
    return _getCachedData(_sectionsKey, Section.fromJson);
  }

  static bool isSectionsCacheValid() {
    return _isCacheValid(_sectionsKey);
  }

  // Subject caching
  static Future<void> cacheSubjects(List<Subject> subjects) async {
    await _cacheData(_subjectsKey, subjects);
  }

  static List<Subject> getCachedSubjects() {
    return _getCachedData(_subjectsKey, Subject.fromJson);
  }

  static bool isSubjectsCacheValid() {
    return _isCacheValid(_subjectsKey);
  }

  // Schedule caching
  static Future<void> cacheSchedules(List<Schedule> schedules) async {
    await _cacheData(_schedulesKey, schedules);
  }

  static List<Schedule> getCachedSchedules() {
    return _getCachedData(_schedulesKey, Schedule.fromJson);
  }

  static bool isSchedulesCacheValid() {
    return _isCacheValid(_schedulesKey, maxAge: const Duration(minutes: 30));
  }

  // Substitution caching
  static Future<void> cacheSubstitutions(List<Substitution> substitutions) async {
    await _cacheData(_substitutionsKey, substitutions);
  }

  static List<Substitution> getCachedSubstitutions() {
    return _getCachedData(_substitutionsKey, Substitution.fromJson);
  }

  static bool isSubstitutionsCacheValid() {
    return _isCacheValid(_substitutionsKey, maxAge: const Duration(minutes: 15));
  }

  // Request caching
  static Future<void> cacheRequests(List<Request> requests) async {
    await _cacheData(_requestsKey, requests);
  }

  static List<Request> getCachedRequests() {
    return _getCachedData(_requestsKey, Request.fromJson);
  }

  static bool isRequestsCacheValid() {
    return _isCacheValid(_requestsKey, maxAge: const Duration(minutes: 30));
  }

  // File caching
  static Future<void> cacheFiles(List<FileModel> files) async {
    await _cacheData(_filesKey, files);
  }

  static List<FileModel> getCachedFiles() {
    return _getCachedData(_filesKey, FileModel.fromJson);
  }

  static bool isFilesCacheValid() {
    return _isCacheValid(_filesKey);
  }

  // Notification caching
  static Future<void> cacheNotifications(List<NotificationModel> notifications) async {
    await _cacheData(_notificationsKey, notifications);
  }

  static List<NotificationModel> getCachedNotifications() {
    return _getCachedData(_notificationsKey, NotificationModel.fromJson);
  }

  static bool isNotificationsCacheValid() {
    return _isCacheValid(_notificationsKey, maxAge: const Duration(minutes: 5));
  }

  // User-specific caching
  static Future<void> cacheUserSchedule(String userId, List<Schedule> schedules) async {
    await _cacheData('${_schedulesKey}_$userId', schedules);
  }

  static List<Schedule> getCachedUserSchedule(String userId) {
    return _getCachedData('${_schedulesKey}_$userId', Schedule.fromJson);
  }

  static bool isUserScheduleCacheValid(String userId) {
    return _isCacheValid('${_schedulesKey}_$userId', maxAge: const Duration(minutes: 30));
  }

  static Future<void> cacheUserRequests(String userId, List<Request> requests) async {
    await _cacheData('${_requestsKey}_$userId', requests);
  }

  static List<Request> getCachedUserRequests(String userId) {
    return _getCachedData('${_requestsKey}_$userId', Request.fromJson);
  }

  static bool isUserRequestsCacheValid(String userId) {
    return _isCacheValid('${_requestsKey}_$userId', maxAge: const Duration(minutes: 30));
  }

  // Sync management
  static Future<void> setLastSyncTime(String key) async {
    await _cacheBox.put('${_lastSyncKey}_$key', DateTime.now().millisecondsSinceEpoch);
  }

  static DateTime? getLastSyncTime(String key) {
    final timestamp = _cacheBox.get('${_lastSyncKey}_$key') as int?;
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  // Cache management
  static Future<void> clearCache() async {
    try {
      await _cacheBox.clear();
      debugPrint('Cache cleared successfully');
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    }
  }

  static Future<void> clearExpiredCache() async {
    try {
      final keys = _cacheBox.keys.toList();
      for (final key in keys) {
        if (key.toString().endsWith('_timestamp')) {
          final dataKey = key.toString().replaceAll('_timestamp', '');
          if (!_isCacheValid(dataKey)) {
            await _cacheBox.delete(key);
            await _cacheBox.delete(dataKey);
          }
        }
      }
      debugPrint('Expired cache cleared successfully');
    } catch (e) {
      debugPrint('Error clearing expired cache: $e');
    }
  }

  static Future<void> invalidateCache(String key) async {
    try {
      await _cacheBox.delete(key);
      await _cacheBox.delete('${key}_timestamp');
      debugPrint('Cache invalidated for key: $key');
    } catch (e) {
      debugPrint('Error invalidating cache for key $key: $e');
    }
  }

  // Cache statistics
  static Map<String, dynamic> getCacheStats() {
    try {
      final keys = _cacheBox.keys.toList();
      final dataKeys = keys.where((key) => !key.toString().endsWith('_timestamp')).toList();
      
      return {
        'total_keys': dataKeys.length,
        'cache_size_bytes': _cacheBox.length,
        'last_cleared': _settingsBox.get('cache_last_cleared'),
        'keys': dataKeys,
      };
    } catch (e) {
      debugPrint('Error getting cache stats: $e');
      return {};
    }
  }

  // Settings
  static Future<void> setCachingEnabled(bool enabled) async {
    await _settingsBox.put('caching_enabled', enabled);
  }

  static bool isCachingEnabled() {
    return _settingsBox.get('caching_enabled', defaultValue: true) as bool;
  }

  static Future<void> setCacheMaxAge(Duration maxAge) async {
    await _settingsBox.put('cache_max_age_minutes', maxAge.inMinutes);
  }

  static Duration getCacheMaxAge() {
    final minutes = _settingsBox.get('cache_max_age_minutes', defaultValue: 60) as int;
    return Duration(minutes: minutes);
  }
}
