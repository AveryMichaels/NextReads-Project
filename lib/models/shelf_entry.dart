import 'package:cloud_firestore/cloud_firestore.dart';

import 'book.dart';

enum ShelfStatus {
  wantToRead('want_to_read', 'Want to read'),
  currentlyReading('currently_reading', 'Currently reading'),
  read('read', 'Read');

  // Value stored in Firestore.
  final String value;

  // Human-readable label for the UI.
  final String label;

  const ShelfStatus(this.value, this.label);

  static ShelfStatus fromValue(String? value) => ShelfStatus.values.firstWhere(
        (s) => s.value == value,
        orElse: () => ShelfStatus.wantToRead,
      );
}

// One book in the signed in user's library, plus their reading state.
// Stored at `users/{uid}/library/{book.id}`.
class ShelfEntry {
  final Book book;
  final ShelfStatus status;

  // Reading progress. Written by the Book Info page via LibraryService.updateProgress
  final int currentPage;
  final int? totalPages;

  // Review fields. Written by the Book Info page via LibraryService.saveReview
  final int? rating;
  final String? review;

  final DateTime? addedAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? updatedAt;

  const ShelfEntry({
    required this.book,
    required this.status,
    this.currentPage = 0,
    this.totalPages,
    this.rating,
    this.review,
    this.addedAt,
    this.startedAt,
    this.finishedAt,
    this.updatedAt,
  });

  // Total pages, falling back to the Open Library median page count.
  int? get effectiveTotalPages => totalPages ?? book.pageCount;

  // 0.0–1.0, or null if the page count is unknown.
  double? get progress {
    final total = effectiveTotalPages;
    if (total == null || total <= 0) return null;
    return (currentPage / total).clamp(0.0, 1.0);
  }

  factory ShelfEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final book = Book.fromMap({...data, 'id': data['id'] ?? doc.id});
    return ShelfEntry(
      book: book,
      status: ShelfStatus.fromValue(data['status'] as String?),
      currentPage: (data['currentPage'] as num?)?.toInt() ?? 0,
      totalPages: (data['totalPages'] as num?)?.toInt(),
      rating: (data['rating'] as num?)?.toInt(),
      review: data['review'] as String?,
      addedAt: _date(data['addedAt']),
      startedAt: _date(data['startedAt']),
      finishedAt: _date(data['finishedAt']),
      updatedAt: _date(data['updatedAt']),
    );
  }
}

DateTime? _date(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
