import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _historyKey = 'recent_searches';
  static const int _maxSearches = 3;

  // Load recent searches
  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  // Add a new search term
  Future<void> addSearchTerm(String term) async {
    if (term.trim().isEmpty) return;
    
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];

    // Remove if already exists so it can be added to the top
    history.removeWhere((item) => item.toLowerCase() == term.toLowerCase());
    
    // Insert at the beginning
    history.insert(0, term.trim());

    // Keep only the most recent (max 3)
    if (history.length > _maxSearches) {
      history = history.sublist(0, _maxSearches);
    }

    await prefs.setStringList(_historyKey, history);
  }

  // Remove a specific search term
  Future<void> removeSearchTerm(String term) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];
    
    history.removeWhere((item) => item.toLowerCase() == term.toLowerCase());
    await prefs.setStringList(_historyKey, history);
  }

  // Clear all recent searches
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
