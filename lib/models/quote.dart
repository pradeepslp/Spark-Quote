class Quote {
  final int? id;
  final String quote;
  final String author;
  final bool isFavorite;

  const Quote({
    this.id,
    required this.quote,
    required this.author,
    this.isFavorite = false,
  });

  /// Convert a Quote object into a Map for SQLite insertion/updates.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'quote': quote,
      'author': author,
      'is_favorite': isFavorite ? 1 : 0,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Create a Quote object from a Map retrieved from SQLite.
  factory Quote.fromMap(Map<String, dynamic> map) {
    return Quote(
      id: map['id'] as int?,
      quote: map['quote'] as String? ?? '',
      author: map['author'] as String? ?? 'Unknown',
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }

  /// Helper to create a copy of the Quote with modified fields.
  Quote copyWith({
    int? id,
    String? quote,
    String? author,
    bool? isFavorite,
  }) {
    return Quote(
      id: id ?? this.id,
      quote: quote ?? this.quote,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quote &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          quote == other.quote &&
          author == other.author &&
          isFavorite == other.isFavorite;

  @override
  int get hashCode =>
      id.hashCode ^ quote.hashCode ^ author.hashCode ^ isFavorite.hashCode;
}
