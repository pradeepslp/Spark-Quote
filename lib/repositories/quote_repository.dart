import '../models/quote.dart';
import '../services/database_helper.dart';

class QuoteRepository {
  final DatabaseHelper _dbHelper;

  QuoteRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<Quote>> fetchAllQuotes() async {
    return await _dbHelper.getAllQuotes();
  }

  Future<int> addQuote(Quote quote) async {
    return await _dbHelper.insertQuote(quote);
  }

  Future<int> editQuote(Quote quote) async {
    return await _dbHelper.updateQuote(quote);
  }

  Future<int> removeQuote(int id) async {
    return await _dbHelper.deleteQuote(id);
  }

  Future<int> getQuotesCount() async {
    return await _dbHelper.getQuoteCount();
  }

  Future<int> updateFavoriteStatus(int id, bool isFavorite) async {
    return await _dbHelper.toggleFavorite(id, isFavorite);
  }

  /// Search/filter quotes by text content or author name.
  Future<List<Quote>> searchQuotes(String query) async {
    final allQuotes = await fetchAllQuotes();
    if (query.trim().isEmpty) return allQuotes;

    final lowerQuery = query.toLowerCase().trim();
    return allQuotes.where((q) {
      return q.quote.toLowerCase().contains(lowerQuery) ||
             q.author.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
