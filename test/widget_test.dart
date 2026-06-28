import 'package:flutter_test/flutter_test.dart';
import 'package:sparkquote/models/quote.dart';
import 'package:sparkquote/providers/quote_provider.dart';
import 'package:sparkquote/repositories/quote_repository.dart';

// Fake Repository for testing provider without SQLite DB
class FakeQuoteRepository extends QuoteRepository {
  final List<Quote> fakeQuotes;
  FakeQuoteRepository(this.fakeQuotes);

  @override
  Future<List<Quote>> fetchAllQuotes() async => List.from(fakeQuotes);

  @override
  Future<int> addQuote(Quote quote) async => 1;

  @override
  Future<int> editQuote(Quote quote) async => 1;

  @override
  Future<int> removeQuote(int id) async => 1;

  @override
  Future<int> updateFavoriteStatus(int id, bool isFavorite) async => 1;
}

void main() {
  group('Quote Model Tests', () {
    test('Quote.toMap() maps fields correctly', () {
      const quote = Quote(id: 1, quote: 'Test text', author: 'Author Name', isFavorite: true);
      final map = quote.toMap();

      expect(map['id'], 1);
      expect(map['quote'], 'Test text');
      expect(map['author'], 'Author Name');
      expect(map['is_favorite'], 1);
    });

    test('Quote.fromMap() creates model correctly', () {
      final map = {
        'id': 42,
        'quote': 'Another test',
        'author': 'Writer',
        'is_favorite': 0,
      };
      final quote = Quote.fromMap(map);

      expect(quote.id, 42);
      expect(quote.quote, 'Another test');
      expect(quote.author, 'Writer');
      expect(quote.isFavorite, false);
    });

    test('Quote.copyWith() updates fields correctly', () {
      const quote = Quote(id: 1, quote: 'Original text', author: 'Original Author', isFavorite: false);
      
      final updated = quote.copyWith(isFavorite: true, quote: 'New text');

      expect(updated.id, 1);
      expect(updated.quote, 'New text');
      expect(updated.author, 'Original Author');
      expect(updated.isFavorite, true);
    });
  });

  group('QuoteProvider Tests', () {
    late List<Quote> sampleQuotes;

    setUp(() {
      sampleQuotes = [
        const Quote(id: 1, quote: 'Quote 1', author: 'Author 1'),
        const Quote(id: 2, quote: 'Quote 2', author: 'Author 2'),
        const Quote(id: 3, quote: 'Quote 3', author: 'Author 3'),
        const Quote(id: 4, quote: 'Quote 4', author: 'Author 4'),
      ];
    });

    test('Initial loading sets random quote', () async {
      final repository = FakeQuoteRepository(sampleQuotes);
      final provider = QuoteProvider(repository: repository);
      
      await provider.loadQuotes();

      expect(provider.quotes.length, 4);
      expect(provider.currentQuote, isNotNull);
      expect(sampleQuotes.contains(provider.currentQuote), true);
    });

    test('getRandomQuote selects non-consecutive quotes', () async {
      final repository = FakeQuoteRepository(sampleQuotes);
      final provider = QuoteProvider(repository: repository);
      
      await provider.loadQuotes();

      int duplicateSequences = 0;
      Quote? previousQuote = provider.currentQuote;

      for (int i = 0; i < 20; i++) {
        provider.getRandomQuote();
        Quote? current = provider.currentQuote;
        
        if (previousQuote?.id == current?.id) {
          duplicateSequences++;
        }
        previousQuote = current;
      }

      // Assert that there are no consecutive duplicate selections
      expect(duplicateSequences, 0);
    });

    test('search query filters quotes correctly', () async {
      final repository = FakeQuoteRepository(sampleQuotes);
      final provider = QuoteProvider(repository: repository);
      
      await provider.loadQuotes();

      // Search by quote text
      provider.setSearchQuery('Quote 2');
      expect(provider.filteredQuotes.length, 1);
      expect(provider.filteredQuotes.first.id, 2);

      // Search by author (case insensitive)
      provider.setSearchQuery('author 3');
      expect(provider.filteredQuotes.length, 1);
      expect(provider.filteredQuotes.first.id, 3);

      // Clear search
      provider.setSearchQuery('');
      expect(provider.filteredQuotes.length, 4);
    });

    test('toggleFavorite updates favorite status', () async {
      final repository = FakeQuoteRepository(sampleQuotes);
      final provider = QuoteProvider(repository: repository);
      
      await provider.loadQuotes();

      final firstQuote = provider.quotes.first;
      expect(firstQuote.isFavorite, false);
      expect(provider.favorites.length, 0);

      await provider.toggleFavorite(firstQuote);

      expect(provider.quotes.first.isFavorite, true);
      expect(provider.favorites.length, 1);
      expect(provider.favorites.first.id, firstQuote.id);
    });
  });
}
