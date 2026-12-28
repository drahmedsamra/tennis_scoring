import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _activeMatchKey = 'tennis_scoring_active_match_v1';
  static const _historyKey = 'tennis_scoring_history_v1';
  static const _settingsKey = 'tennis_scoring_settings_v1';

  Future<Map<String, dynamic>?> readActiveMatch() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_activeMatchKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeActiveMatch(Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeMatchKey, jsonEncode(json));
  }

  Future<void> clearActiveMatch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeMatchKey);
  }

  Future<List<Map<String, dynamic>>> readHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeHistory(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, jsonEncode(items));
  }

  Future<Map<String, dynamic>?> readSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeSettings(Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(json));
  }
}
