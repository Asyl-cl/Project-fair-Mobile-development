import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyUser = 'user_data';
  static const _keyScores = 'leaderboard';
  static const _keyBest = 'best_score';
  static const _keyCoins = 'total_coins';
  static const _keySkin = 'selected_skin';
  static const _keyGames = 'games_played';

  // ── User ──────────────────────────────────────────────────────────────────
  Future<Map<String, String>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUser);
    if (raw == null) return null;
    return Map<String, String>.from(jsonDecode(raw));
  }

  Future<void> saveUser(String name, String email, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode({
      'name': name,
      'email': email,
      'role': role,
    }));
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
  }

  // ── Scores / Leaderboard ──────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyScores);
    if (raw == null) return _defaultLeaderboard();
    final list = List<Map<String, dynamic>>.from(
        (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)));
    list.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return list.take(10).toList();
  }

  Future<void> addScore(String name, int score, int level, int coins) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyScores);
    final list = raw != null
        ? List<Map<String, dynamic>>.from(
            (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)))
        : <Map<String, dynamic>>[];

    list.add({
      'name': name,
      'score': score,
      'level': level,
      'coins': coins,
      'date': DateTime.now().toIso8601String(),
    });
    list.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    await prefs.setString(_keyScores, jsonEncode(list.take(20).toList()));

    // Update best
    final best = prefs.getInt(_keyBest) ?? 0;
    if (score > best) await prefs.setInt(_keyBest, score);

    // Update coins
    final saved = prefs.getInt(_keyCoins) ?? 0;
    await prefs.setInt(_keyCoins, saved + coins);

    // Update games
    final games = prefs.getInt(_keyGames) ?? 0;
    await prefs.setInt(_keyGames, games + 1);
  }

  Future<int> getBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyBest) ?? 0;
  }

  Future<int> getTotalCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCoins) ?? 0;
  }

  Future<int> getGamesPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyGames) ?? 0;
  }

  // ── Skin ──────────────────────────────────────────────────────────────────
  Future<String> getSelectedSkin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySkin) ?? 'default';
  }

  Future<void> saveSkin(String skinId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySkin, skinId);
  }

  List<Map<String, dynamic>> _defaultLeaderboard() => [
        {'name': 'Нурлан', 'score': 9850, 'level': 5, 'coins': 42},
        {'name': 'Айгерим', 'score': 7200, 'level': 4, 'coins': 31},
        {'name': 'Данияр', 'score': 6100, 'level': 3, 'coins': 25},
        {'name': 'Медина', 'score': 5430, 'level': 3, 'coins': 20},
        {'name': 'Арман', 'score': 4200, 'level': 2, 'coins': 18},
      ];
}
