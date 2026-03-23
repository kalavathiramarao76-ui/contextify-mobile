import 'package:shared_preferences/shared_preferences.dart';
import '../models/analysis_result.dart';

class StorageService {
  static const String _apiKeyKey = 'api_key';
  static const String _themeModeKey = 'theme_mode';
  static const String _historyKey = 'analysis_history';
  static const String _analysisCountKey = 'analysis_count';
  static const int _maxHistory = 50;

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    if (_prefs == null) {
      throw StateError(
          'StorageService not initialized. Call StorageService.init() first.');
    }
    return _prefs!;
  }

  // API Key
  static Future<void> saveApiKey(String apiKey) async {
    await _instance.setString(_apiKeyKey, apiKey);
  }

  static String getApiKey() {
    return _instance.getString(_apiKeyKey) ?? '';
  }

  // Theme
  static Future<void> saveThemeMode(String mode) async {
    await _instance.setString(_themeModeKey, mode);
  }

  static String getThemeMode() {
    return _instance.getString(_themeModeKey) ?? 'system';
  }

  // Analysis Count
  static int getAnalysisCount() {
    return _instance.getInt(_analysisCountKey) ?? 0;
  }

  static Future<void> incrementAnalysisCount() async {
    final count = getAnalysisCount();
    await _instance.setInt(_analysisCountKey, count + 1);
  }

  // History
  static List<AnalysisResult> getHistory() {
    final historyJson = _instance.getStringList(_historyKey) ?? [];
    return historyJson.map((json) {
      try {
        return AnalysisResult.fromJsonString(json);
      } catch (_) {
        return null;
      }
    }).whereType<AnalysisResult>().toList();
  }

  static Future<void> addToHistory(AnalysisResult result) async {
    final history = getHistory();
    history.insert(0, result);

    // Keep only last 50
    final trimmed = history.take(_maxHistory).toList();
    final jsonList = trimmed.map((r) => r.toJsonString()).toList();
    await _instance.setStringList(_historyKey, jsonList);
    await incrementAnalysisCount();
  }

  static Future<void> removeFromHistory(int index) async {
    final history = getHistory();
    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      final jsonList = history.map((r) => r.toJsonString()).toList();
      await _instance.setStringList(_historyKey, jsonList);
    }
  }

  static Future<void> clearHistory() async {
    await _instance.setStringList(_historyKey, []);
  }
}
