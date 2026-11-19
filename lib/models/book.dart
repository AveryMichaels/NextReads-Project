// A book built from Open Library search results and stored
// inside each user's library documents in Firestore.

// [id] is the Open Library work id, e.g. `OL45883W`. It is also used as the
// Firestore document id under `users/{uid}/library/{id}`, so the same book is
// never stored twice for one user.
class Book {
  final String id;
  final String title;
  final List<String> authors;
  final int? coverId;
  final int? firstPublishYear;
  final int? pageCount;
  final List<String> subjects;

  const Book({
    required this.id,
    required this.title,
    this.authors = const [],
    this.coverId,
    this.firstPublishYear,
    this.pageCount,
    this.subjects = const [],
  });

  // "Author One, Author Two" or "Unknown author".
  String get authorText =>
      authors.isEmpty ? 'Unknown author' : authors.take(2).join(', ');

  // Cover image URL.
  String? coverUrl({String size = 'M'}) => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';

  // Link to the book's page on openlibrary.org.
  String get openLibraryUrl => 'https://openlibrary.org/works/$id';

  // Builds a [Book] from one entry of an Open Library search response
  // (`docs[]` from /search.json).
  factory Book.fromOpenLibrary(Map<String, dynamic> json) {
    final key = (json['key'] as String?) ?? '';
    return Book(
      id: key.split('/').last,
      title: (json['title'] as String?) ?? 'Untitled',
      authors: _stringList(json['author_name']),
      coverId: _asInt(json['cover_i']),
      firstPublishYear: _asInt(json['first_publish_year']),
      pageCount: _asInt(json['number_of_pages_median']),
      subjects: _stringList(json['subject']).take(10).toList(),
    );
  }

  // Fields written into Firestore.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'authors': authors,
        'coverId': coverId,
        'firstPublishYear': firstPublishYear,
        'pageCount': pageCount,
        'subjects': subjects,
      };

  factory Book.fromMap(Map<String, dynamic> map) => Book(
        id: (map['id'] as String?) ?? '',
        title: (map['title'] as String?) ?? 'Untitled',
        authors: _stringList(map['authors']),
        coverId: _asInt(map['coverId']),
        firstPublishYear: _asInt(map['firstPublishYear']),
        pageCount: _asInt(map['pageCount']),
        subjects: _stringList(map['subjects']),
      );

  @override
  bool operator ==(Object other) => other is Book && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

List<String> _stringList(dynamic value) =>
    value is List ? value.whereType<String>().toList() : const [];

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
