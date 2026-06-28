import 'dart:math';
import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../repositories/quote_repository.dart';

class QuoteProvider extends ChangeNotifier {
  final QuoteRepository _repository;

  List<Quote> _quotes = [];
  List<Quote> _favorites = [];
  List<Quote> _filteredQuotes = [];
  Quote? _currentQuote;
  int? _lastQuoteId;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isDarkMode = false;

  QuoteProvider({QuoteRepository? repository})
      : _repository = repository ?? QuoteRepository() {
    loadQuotes();
  }

  // Getters
  List<Quote> get quotes => _quotes;
  List<Quote> get favorites => _favorites;
  List<Quote> get filteredQuotes => _filteredQuotes;
  Quote? get currentQuote => _currentQuote;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;

  /// Load all quotes from the SQLite database.
  Future<void> loadQuotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _quotes = await _repository.fetchAllQuotes();
      _favorites = _quotes.where((q) => q.isFavorite).toList();
      _filterQuotesList();

      // Set initial random quote on startup
      if (_currentQuote == null && _quotes.isNotEmpty) {
        getRandomQuote();
      } else if (_currentQuote != null) {
        // If the current quote was modified or deleted, synchronize it
        final matchingQuoteIndex = _quotes.indexWhere((q) => q.id == _currentQuote!.id);
        if (matchingQuoteIndex != -1) {
          _currentQuote = _quotes[matchingQuoteIndex];
        } else {
          getRandomQuote();
        }
      }
    } catch (e) {
      debugPrint('Error loading quotes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Select a random quote, guaranteeing non-consecutive duplicates if possible.
  void getRandomQuote() {
    if (_quotes.isEmpty) {
      _currentQuote = null;
      _lastQuoteId = null;
      notifyListeners();
      return;
    }

    if (_quotes.length == 1) {
      _currentQuote = _quotes.first;
      _lastQuoteId = _currentQuote!.id;
      notifyListeners();
      return;
    }

    final random = Random();
    Quote candidate;
    int maxAttempts = 15;
    int attempts = 0;

    do {
      candidate = _quotes[random.nextInt(_quotes.length)];
      attempts++;
    } while (candidate.id == _lastQuoteId && attempts < maxAttempts);

    _currentQuote = candidate;
    _lastQuoteId = candidate.id;
    notifyListeners();
  }

  /// Add a new quote to the database and reload state.
  Future<void> addQuote(String text, String author) async {
    final newQuote = Quote(quote: text, author: author);
    await _repository.addQuote(newQuote);
    await loadQuotes();
  }

  /// Update an existing quote in the database and reload state.
  Future<void> updateQuote(Quote quote) async {
    await _repository.editQuote(quote);
    await loadQuotes();
  }

  /// Delete a quote from the database.
  Future<void> deleteQuote(int id) async {
    await _repository.removeQuote(id);
    // If the deleted quote is currently displayed, clear last ID so next select works
    if (_currentQuote?.id == id) {
      _currentQuote = null;
    }
    await loadQuotes();
  }

  /// Toggle the favorite status of a quote.
  Future<void> toggleFavorite(Quote quote) async {
    final newFavoriteStatus = !quote.isFavorite;
    await _repository.updateFavoriteStatus(quote.id!, newFavoriteStatus);
    
    // Optimistic UI updates
    final updatedQuote = quote.copyWith(isFavorite: newFavoriteStatus);
    
    // Update main quote list
    final mainIndex = _quotes.indexWhere((q) => q.id == quote.id);
    if (mainIndex != -1) {
      _quotes[mainIndex] = updatedQuote;
    }

    // Update current quote if it's the one toggled
    if (_currentQuote?.id == quote.id) {
      _currentQuote = updatedQuote;
    }

    // Update favorites list
    if (newFavoriteStatus) {
      if (!_favorites.any((q) => q.id == quote.id)) {
        _favorites.insert(0, updatedQuote);
      }
    } else {
      _favorites.removeWhere((q) => q.id == quote.id);
    }

    _filterQuotesList();
    notifyListeners();
  }

  /// Update search query and filter lists.
  void setSearchQuery(String query) {
    _searchQuery = query;
    _filterQuotesList();
    notifyListeners();
  }

  /// Toggle Dark/Light mode theme state.
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void _filterQuotesList() {
    if (_searchQuery.trim().isEmpty) {
      _filteredQuotes = List.from(_quotes);
    } else {
      final query = _searchQuery.toLowerCase().trim();
      _filteredQuotes = _quotes.where((q) {
        return q.quote.toLowerCase().contains(query) ||
            q.author.toLowerCase().contains(query);
      }).toList();
    }
  }
}
