import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/quote.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sparkquote.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL DEFAULT 0'; // 0 = false, 1 = true

    await db.execute('''
CREATE TABLE quotes (
  id $idType,
  quote $textType,
  author $textType,
  is_favorite $boolType
)
''');

    await _seedDatabase(db);
  }

  Future _seedDatabase(Database db) async {
    final List<Map<String, dynamic>> initialQuotes = [
      {"quote": "The only way to do great work is to love what you do.", "author": "Steve Jobs", "is_favorite": 0},
      {"quote": "In the middle of difficulty lies opportunity.", "author": "Albert Einstein", "is_favorite": 0},
      {"quote": "Believe you can and you're halfway there.", "author": "Theodore Roosevelt", "is_favorite": 0},
      {"quote": "It always seems impossible until it's done.", "author": "Nelson Mandela", "is_favorite": 0},
      {"quote": "The mind is everything. What you think you become.", "author": "Buddha", "is_favorite": 0},
      {"quote": "Your time is limited, so don't waste it living someone else's life.", "author": "Steve Jobs", "is_favorite": 0},
      {"quote": "The best way to predict the future is to create it.", "author": "Peter Drucker", "is_favorite": 0},
      {"quote": "Success is not final, failure is not fatal: it is the courage to continue that counts.", "author": "Winston Churchill", "is_favorite": 0},
      {"quote": "You miss 100% of the shots you don't take.", "author": "Wayne Gretzky", "is_favorite": 0},
      {"quote": "Act as if what you do makes a difference. It does.", "author": "William James", "is_favorite": 0},
      {"quote": "Strive not to be a success, but rather to be of value.", "author": "Albert Einstein", "is_favorite": 0},
      {"quote": "Whether you think you can or think you can't, you're right.", "author": "Henry Ford", "is_favorite": 0},
      {"quote": "The only limit to our realization of tomorrow will be our doubts of today.", "author": "Franklin D. Roosevelt", "is_favorite": 0},
      {"quote": "Happiness is not something ready-made. It comes from your own actions.", "author": "Dalai Lama", "is_favorite": 0},
      {"quote": "It does not matter how slowly you go as long as you do not stop.", "author": "Confucius", "is_favorite": 0},
      {"quote": "We may encounter many defeats but we must not be defeated.", "author": "Maya Angelou", "is_favorite": 0},
      {"quote": "The secret of getting ahead is getting started.", "author": "Mark Twain", "is_favorite": 0},
      {"quote": "Don't watch the clock; do what it does. Keep going.", "author": "Sam Levenson", "is_favorite": 0},
      {"quote": "Keep your face always toward the sunshine—and shadows will fall behind you.", "author": "Walt Whitman", "is_favorite": 0},
      {"quote": "You must be the change you wish to see in the world.", "author": "Mahatma Gandhi", "is_favorite": 0},
      {"quote": "Do what you can, with what you have, where you are.", "author": "Theodore Roosevelt", "is_favorite": 0},
      {"quote": "Dream big and dare to fail.", "author": "Norman Vaughan", "is_favorite": 0},
      {"quote": "If you want to lift yourself up, lift up someone else.", "author": "Booker T. Washington", "is_favorite": 0},
      {"quote": "Limit your 'always' and your 'nevers'.", "author": "Amy Clover", "is_favorite": 0},
      {"quote": "Nothing is impossible, the word itself says 'I'm possible'!", "author": "Audrey Hepburn", "is_favorite": 0},
      {"quote": "The best and most beautiful things in the world cannot be seen or even touched - they must be felt with the heart.", "author": "Helen Keller", "is_favorite": 0},
      {"quote": "I have not failed. I've just found 10,000 ways that won't work.", "author": "Thomas A. Edison", "is_favorite": 0},
      {"quote": "Start where you are. Use what you have. Do what you can.", "author": "Arthur Ashe", "is_favorite": 0},
      {"quote": "What you do makes a difference, and you have to decide what kind of difference you want to make.", "author": "Jane Goodall", "is_favorite": 0},
      {"quote": "An obstacle is often a stepping stone.", "author": "William Prescott", "is_favorite": 0},
      {"quote": "Failure is simply the opportunity to begin again, this time more intelligently.", "author": "Henry Ford", "is_favorite": 0},
      {"quote": "If you cannot do great things, do small things in a great way.", "author": "Napoleon Hill", "is_favorite": 0},
      {"quote": "Everything you've ever wanted is on the other side of fear.", "author": "George Addair", "is_favorite": 0},
      {"quote": "Go confidently in the direction of your dreams. Live the life you have imagined.", "author": "Henry David Thoreau", "is_favorite": 0},
      {"quote": "You do not find a happy life. You make it.", "author": "Camilla Eyring Kimball", "is_favorite": 0},
      {"quote": "The power of imagination makes us infinite.", "author": "John Muir", "is_favorite": 0},
      {"quote": "Every moment is a fresh beginning.", "author": "T.S. Eliot", "is_favorite": 0},
      {"quote": "Never bend your head. Always hold it high. Look the world straight in the eye.", "author": "Helen Keller", "is_favorite": 0},
      {"quote": "Change your thoughts and you change your world.", "author": "Norman Vincent Peale", "is_favorite": 0},
      {"quote": "We generate fears while we sit. We overcome them by action.", "author": "Dr. Henry Link", "is_favorite": 0},
      {"quote": "With the new day comes new strength and new thoughts.", "author": "Eleanor Roosevelt", "is_favorite": 0},
      {"quote": "Quality is not an act, it is a habit.", "author": "Aristotle", "is_favorite": 0},
      {"quote": "Hardships often prepare ordinary people for an extraordinary destiny.", "author": "C.S. Lewis", "is_favorite": 0},
      {"quote": "Be yourself; everyone else is already taken.", "author": "Oscar Wilde", "is_favorite": 0},
      {"quote": "If you look at what you have in life, you'll always have more.", "author": "Oprah Winfrey", "is_favorite": 0},
      {"quote": "Concentrate all your thoughts upon the work at hand. The sun's rays do not burn until brought to a focus.", "author": "Alexander Graham Bell", "is_favorite": 0},
      {"quote": "You are never too old to set another goal or to dream a new dream.", "author": "C.S. Lewis", "is_favorite": 0},
      {"quote": "Great minds discuss ideas; average minds discuss events; small minds discuss people.", "author": "Eleanor Roosevelt", "is_favorite": 0},
      {"quote": "Do one thing every day that scares you.", "author": "Eleanor Roosevelt", "is_favorite": 0},
      {"quote": "Build your own dreams, or someone else will hire you to build theirs.", "author": "Farrah Gray", "is_favorite": 0}
    ];

    final batch = db.batch();
    for (var quoteData in initialQuotes) {
      batch.insert('quotes', quoteData);
    }
    await batch.commit(noResult: true);
  }

  Future<int> insertQuote(Quote quote) async {
    final db = await instance.database;
    return await db.insert('quotes', quote.toMap());
  }

  Future<int> updateQuote(Quote quote) async {
    final db = await instance.database;
    return await db.update(
      'quotes',
      quote.toMap(),
      where: 'id = ?',
      whereArgs: [quote.id],
    );
  }

  Future<int> deleteQuote(int id) async {
    final db = await instance.database;
    return await db.delete(
      'quotes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Quote>> getAllQuotes() async {
    final db = await instance.database;
    final result = await db.query('quotes', orderBy: 'id DESC');
    return result.map((json) => Quote.fromMap(json)).toList();
  }

  Future<int> getQuoteCount() async {
    final db = await instance.database;
    final result = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM quotes'),
    );
    return result ?? 0;
  }

  Future<int> toggleFavorite(int id, bool isFavorite) async {
    final db = await instance.database;
    return await db.update(
      'quotes',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
