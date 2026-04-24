import 'dart:async';
import 'package:flutter/material.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Services/search_history_service.dart';

enum SearchState { idle, loading, results, empty }

class SearchViewModel extends ChangeNotifier {
  final SearchHistoryService _historyService = SearchHistoryService();
  
  List<String> _recentSearches = [];
  List<String> get recentSearches => _recentSearches;

  SearchState _state = SearchState.idle;
  SearchState get state => _state;

  List<dynamic> _searchResults = [];
  List<dynamic> get searchResults => _searchResults;

  String _currentQuery = '';
  String get currentQuery => _currentQuery;

  Timer? _debounce;

  SearchViewModel() {
    loadHistory();
  }

  Future<void> loadHistory() async {
    _recentSearches = await _historyService.getRecentSearches();
    notifyListeners();
  }

  Future<void> removeHistoryItem(String term) async {
    await _historyService.removeSearchTerm(term);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await _historyService.clearHistory();
    await loadHistory();
  }

  Future<void> saveSearch(String term) async {
    if (term.trim().isNotEmpty) {
      await _historyService.addSearchTerm(term);
      await loadHistory();
    }
  }

  void clearSearch() {
    _currentQuery = '';
    _state = SearchState.idle;
    _searchResults = [];
    notifyListeners();
  }

  void onQueryChanged(
    String query, {
    required List<DealsModel> deals,
    required List<PizzaModel> pizzas,
    required List<BurgerModel> burgers,
    required List<DesertModel> deserts,
    required List<DrinksModel> drinks,
  }) {
    _currentQuery = query;

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().isEmpty) {
      _state = SearchState.idle;
      _searchResults = [];
      notifyListeners();
      return;
    }

    _state = SearchState.loading;
    notifyListeners();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(query, deals, pizzas, burgers, deserts, drinks);
    });
  }

  void _performSearch(
    String query,
    List<DealsModel> deals,
    List<PizzaModel> pizzas,
    List<BurgerModel> burgers,
    List<DesertModel> deserts,
    List<DrinksModel> drinks,
  ) {
    if (_currentQuery != query) return;

    List<dynamic> allItems = [];
    allItems.addAll(deals);
    allItems.addAll(pizzas);
    allItems.addAll(burgers);
    allItems.addAll(deserts);
    allItems.addAll(drinks);

    final lowercaseQuery = query.toLowerCase();

    _searchResults = allItems.where((item) {
      String searchStr = '';
      if (item is DealsModel) {
        searchStr = "${item.title} ${item.description} ${item.subtitle}";
      } else if (item is PizzaModel) {
        searchStr = "${item.name ?? ''} ${item.description ?? ''}";
      } else if (item is BurgerModel) {
        searchStr = "${item.name ?? ''} ${item.description ?? ''}";
      } else if (item is DesertModel) {
        searchStr = "${item.name ?? ''} ${item.description ?? ''}";
      } else if (item is DrinksModel) {
        searchStr = "${item.name ?? ''}";
      }
      return searchStr.toLowerCase().contains(lowercaseQuery);
    }).toList();

    _state = _searchResults.isEmpty ? SearchState.empty : SearchState.results;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
