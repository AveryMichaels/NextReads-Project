import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

// Thrown when Open Library can't be reached or returns an error.
class OpenLibraryException implements Exception {
  final String message;
  const OpenLibraryException(this.message);
  @override
  String toString() => message;
}

// One page of search results.
class BookSearchPage {
  final List<Book> books;
  final int totalResults;
  final int page;

  const BookSearchPage({
    required this.books,
    required this.totalResults,
    required this.page,
  });

  bool get hasMore => page * OpenLibraryService.pageSize < totalResults;
}

// Extra details for a single work (can be used by the Book Info page).
class WorkDetails {
  final String? description;
  final List<String> subjects;
  const WorkDetails({this.description, this.subjects = const []});
}

// Thin wrapper around the Open Library REST API.
// Docs: https://openlibrary.org/developers/api
class OpenLibraryService {
  OpenLibraryService({http.Client? client}) : _client = client ?? http.Client();

  // Shared instance so screens don't each create their own HTTP client.
  static final OpenLibraryService instance = OpenLibraryService();

  static const int pageSize = 20;
  static const _host = 'openlibrary.org';
  static const _searchFields =
      'key,title,author_name,cover_i,first_publish_year,number_of_pages_median,subject';

  final http.Client _client;

  // Searches by title, author, or keywords.
  Future<BookSearchPage> search(String query, {int page = 1}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const BookSearchPage(books: [], totalResults: 0, page: 1);
    }
    final json = await _getJson(Uri.https(_host, '/search.json', {
      'q': trimmed,
      'fields': _searchFields,
      'limit': '$pageSize',
      'page': '$page',
    }));
    final docs = (json['docs'] as List?) ?? const [];
    return BookSearchPage(
      books: docs
          .whereType<Map<String, dynamic>>()
          .map(Book.fromOpenLibrary)
          .where((b) => b.id.isNotEmpty)
          .toList(),
      totalResults: (json['numFound'] as num?)?.toInt() ?? 0,
      page: page,
    );
  }

  // Description and subjects (genres) for one work.
  // For the Book Info page: `OpenLibraryService.instance.workDetails(book.id)`.
  Future<WorkDetails> workDetails(String workId) async {
    final json = await _getJson(Uri.https(_host, '/works/$workId.json'));
    final raw = json['description'];
    final description = raw is String
        ? raw
        : raw is Map
            ? raw['value'] as String?
            : null;
    return WorkDetails(
      description: description,
      subjects:
          ((json['subjects'] as List?) ?? const []).whereType<String>().toList(),
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const OpenLibraryException(
          "Couldn't reach Open Library. Check your connection and try again.");
    }
    if (response.statusCode != 200) {
      throw OpenLibraryException(
          'Open Library returned an error (${response.statusCode}).');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const OpenLibraryException('Unexpected response from Open Library.');
    }
    return decoded;
  }
}
