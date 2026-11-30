import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/book.dart';
import '../models/shelf_entry.dart';

// Reads and writes the signed in user's library in Firestore.

// Data layout:
// users/{uid}/library/{bookId}: book fields + status, progress, review

// Every screen should go through this class instead of touching Firestore
// directly, so the data shape stays consistent across the screens.
class LibraryService {
  LibraryService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  static final LibraryService instance = LibraryService();

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('LibraryService used while no user is signed in.');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _library =>
      _db.collection('users').doc(_uid).collection('library');

  // Every book in the user's library, most recently updated first.
  Stream<List<ShelfEntry>> watchLibrary() =>
      _library.snapshots().map((snap) => _sorted(snap.docs));

  // Books on one shelf, most recently updated first.
  // Sorted on the device so no Firestore index is required.
  Stream<List<ShelfEntry>> watchShelf(ShelfStatus status) => _library
      .where('status', isEqualTo: status.value)
      .snapshots()
      .map((snap) => _sorted(snap.docs));

  // A single entry, or null if the book isn't in the library.
  // Useful for the Book Info page to show current status/progress/review.
  Stream<ShelfEntry?> watchEntry(String bookId) => _library
      .doc(bookId)
      .snapshots()
      .map((doc) => doc.exists ? ShelfEntry.fromDoc(doc) : null);

  // Adds book to status, or moves it there if it's already saved.
  Future<void> addToShelf(Book book, ShelfStatus status) async {
    final ref = _library.doc(book.id);
    final existing = await ref.get();
    if (existing.exists) {
      await moveToShelf(book.id, status);
      return;
    }
    await ref.set({
      ...book.toMap(),
      'status': status.value,
      if (status == ShelfStatus.read)
        'currentPage': book.pageCount // If the book is marked as read, set currentPage to total pages
      else
        'currentPage': 0,
      'totalPages': book.pageCount,
      'rating': null,
      'review': null,
      'addedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      // 'startedAt': status == ShelfStatus.currentlyReading
      //     ? FieldValue.serverTimestamp()
      //     : null,
      // 'finishedAt': status == ShelfStatus.read
      //     ? FieldValue.serverTimestamp()
      //     : null,
      'startedAt': null, // Optional fields, can be set late by the user.
      'finishedAt': null,
    });
  }

  // Moves a saved book to another shelf, with start/finish dates.
  Future<void> moveToShelf(String bookId, ShelfStatus status) async {
    final ref = _library.doc(bookId);
    final data = <String, dynamic>{
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    switch (status) {
      case ShelfStatus.currentlyReading:
        data['startedAt'] = FieldValue.serverTimestamp();
        data['finishedAt'] = null;
      case ShelfStatus.read:
        data['finishedAt'] = FieldValue.serverTimestamp();
        final snap = await ref.get();
        final docData = snap.data();
        final total = (docData?['totalPages'] as num?)?.toInt();
        if (total != null) data['currentPage'] = total;
        if (docData?['startedAt'] == null) {
          // If book was never started, set startedAt to now
          data['startedAt'] = FieldValue.serverTimestamp();
        }
      case ShelfStatus.wantToRead:
        data['currentPage'] = 0;
        data['startedAt'] = null;
        data['finishedAt'] = null;
    }
    await ref.update(data);
  }

  // Updates reading progress for the Book Info page.
  Future<void> updateProgress(
    String bookId,
    int currentPage, {
    int? totalPages,
  }) {
    return _library.doc(bookId).update({
      'currentPage': currentPage,
      if (totalPages != null) 'totalPages': totalPages,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Updates the optional reading dates for a saved book.
  Future<void> updateReadingDates(
    String bookId, {
    DateTime? startedAt,
    DateTime? finishedAt,
  }) {
    return _library.doc(bookId).update({
      'startedAt': startedAt == null ? null : Timestamp.fromDate(startedAt),
      'finishedAt': finishedAt == null ? null : Timestamp.fromDate(finishedAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Saves a rating (1–5) and/or written review for the Book Info page.
  Future<void> saveReview(String bookId, {int? rating, String? review}) {
    return _library.doc(bookId).update({
      if (rating != null) 'rating': rating,
      if (review != null) 'review': review,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromShelf(String bookId) => _library.doc(bookId).delete();

  // Puts a removed entry back exactly as it was (used for "Undo").
  Future<void> restore(ShelfEntry entry) {
    return _library.doc(entry.book.id).set({
      ...entry.book.toMap(),
      'status': entry.status.value,
      'currentPage': entry.currentPage,
      'totalPages': entry.totalPages,
      'rating': entry.rating,
      'review': entry.review,
      'addedAt': _ts(entry.addedAt),
      'startedAt': _ts(entry.startedAt),
      'finishedAt': _ts(entry.finishedAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static List<ShelfEntry> _sorted(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final entries = docs.map(ShelfEntry.fromDoc).toList();
    entries.sort((a, b) {
      final at = a.updatedAt ?? DateTime.now();
      final bt = b.updatedAt ?? DateTime.now();
      return bt.compareTo(at);
    });
    return entries;
  }

  static Timestamp? _ts(DateTime? d) =>
      d == null ? null : Timestamp.fromDate(d);
}
