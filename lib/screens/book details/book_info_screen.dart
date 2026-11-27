import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../models/shelf_entry.dart';
import '../../services/library_service.dart';
import '../../services/open_library_service.dart';
import 'widgets/book_header.dart';
import 'widgets/book_description_section.dart';
import 'widgets/book_review_section.dart';
import 'widgets/reading_dates_section.dart';
import 'widgets/reading_progress_section.dart';
import 'widgets/reading_status_section.dart';

class BookInfoScreen extends StatefulWidget {
  final Book book;

  const BookInfoScreen({super.key, required this.book});

  @override
  State<BookInfoScreen> createState() => _BookInfoScreenState();
}

class _BookInfoScreenState extends State<BookInfoScreen> {
  final LibraryService _library = LibraryService.instance;
  late Future<WorkDetails> _detailsFuture;

  final TextEditingController _pageController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();

  final FocusNode _pageFocus = FocusNode();
  final FocusNode _reviewFocus = FocusNode();

  bool _savingProgress = false;
  bool _savingReview = false;
  int? _selectedRating;

  String? _lastSyncedEntryId;
  String? _lastSyncedReview;

  @override
  void initState() {
    super.initState();
    _detailsFuture = OpenLibraryService.instance.workDetails(widget.book.id);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _reviewController.dispose();
    _pageFocus.dispose();
    _reviewFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _selectStatus(ShelfEntry? entry, ShelfStatus status) async {
    try {
      if (entry == null) {
        await _library.addToShelf(widget.book, status);
      } else if (entry.status != status) {
        await _library.moveToShelf(widget.book.id, status);
      }

      _showMessage('Reading status updated.');
    } catch (e) {
      _showMessage('Error updating reading status: $e');
    }
  }

  Future<void> _updateDate(
    String bookId, {
    required DateTime? startedAt,
    required DateTime? finishedAt,
  }) async {
    try {
      await _library.updateReadingDates(
        bookId,
        startedAt: startedAt,
        finishedAt: finishedAt,
      );
      _showMessage('Reading dates updated.');
    } catch (e) {
      _showMessage('Could not update dates: $e');
    }
  }

  Future<void> _saveProgress(ShelfEntry entry) async {
    final page = int.tryParse(_pageController.text.trim());

    if (page == null || page < 0) {
      _showMessage('Please enter a valid page number.');
      return;
    }

    final total = entry.effectiveTotalPages;
    if (total != null && page > total) {
      _showMessage('Page number cannot exceed ($total).');
      return;
    }

    setState(() => _savingProgress = true);

    try {
      await _library.updateProgress(
        widget.book.id,
        page,
        totalPages: entry.totalPages ?? widget.book.pageCount,
      );
      _showMessage('Reading progress updated.');
    } catch (e) {
      _showMessage('Could not update progress: $e');
    } finally {
      if (mounted) setState(() => _savingProgress = false);
    }
  }

  Future<void> _saveReview(ShelfEntry entry) async {
    if (entry.status != ShelfStatus.read) {
      _showMessage('Mark this book as read before adding a review.');
      return;
    }

    if (_selectedRating == null && _reviewController.text.trim().isEmpty) {
      _showMessage('Add a rating or write a review first.');
      return;
    }

    setState(() => _savingReview = true);

    try {
      await _library.saveReview(
        widget.book.id,
        rating: _selectedRating,
        review: _reviewController.text.trim(),
      );
      _showMessage('Review saved.');
    } catch (e) {
      _showMessage('Could not save review: $e');
    } finally {
      if (mounted) setState(() => _savingReview = false);
    }
  }

  void _syncEntryFields(ShelfEntry? entry) {
    if (entry == null) {
      _lastSyncedEntryId = null;
      _lastSyncedReview = null;
      return;
    }

    if (_lastSyncedEntryId != entry.book.id) {
      _lastSyncedEntryId = entry.book.id;
      _pageController.text = entry.currentPage.toString();
      _selectedRating = entry.rating;
      _reviewController.text = entry.review ?? '';
      _lastSyncedReview = entry.review;
      return;
    }

    if (!_pageFocus.hasFocus &&
        _pageController.text != entry.currentPage.toString()) {
      _pageController.text = entry.currentPage.toString();
    }

    if (!_reviewFocus.hasFocus && _lastSyncedReview != entry.review) {
      _reviewController.text = entry.review ?? '';
      _lastSyncedReview = entry.review;
      _selectedRating = entry.rating;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: StreamBuilder<ShelfEntry?>(
        stream: _library.watchEntry(widget.book.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load your library entry.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final entry = snapshot.data;
          _syncEntryFields(entry);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BookHeader(book: widget.book),
                    const SizedBox(height: 16),
                    ReadingStatusSection(
                      entry: entry,
                      onStatusSelected: (status) =>
                          _selectStatus(entry, status),
                    ),
                    if (entry != null &&
                        entry.status != ShelfStatus.wantToRead) ...[
                      const SizedBox(height: 16),
                      ReadingProgressSection(
                        entry: entry,
                        pageController: _pageController,
                        pageFocus: _pageFocus,
                        isSaving: _savingProgress,
                        onSave: () => _saveProgress(entry),
                      ),
                      const SizedBox(height: 16),
                      ReadingDatesSection(
                        entry: entry,
                        onStartedDateSelected: (date) => _updateDate(
                          widget.book.id,
                          startedAt: date,
                          finishedAt: entry.finishedAt,
                        ),
                        onFinishedDateSelected: entry.status == ShelfStatus.read
                            ? (date) => _updateDate(
                                  widget.book.id,
                                  startedAt: entry.startedAt,
                                  finishedAt: date,
                                )
                            : null,
                        onClearStartedDate: entry.startedAt == null
                            ? null
                            : () => _updateDate(
                                  widget.book.id,
                                  startedAt: null,
                                  finishedAt: entry.finishedAt,
                                ),
                        onClearFinishedDate: entry.finishedAt == null
                            ? null
                            : () => _updateDate(
                                  widget.book.id,
                                  startedAt: entry.startedAt,
                                  finishedAt: null,
                                ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    BookDescriptionSection(
                      detailsFuture: _detailsFuture,
                      book: widget.book,
                      onRetry: () {
                        setState(() {
                          _detailsFuture = OpenLibraryService.instance
                              .workDetails(widget.book.id);
                        });
                      },
                    ),
                    if (entry != null) ...[
                      const SizedBox(height: 16),
                      BookReviewSection(
                        entry: entry,
                        selectedRating: _selectedRating,
                        onRatingSelected: (rating) {
                          setState(() => _selectedRating = rating);
                        },
                        reviewController: _reviewController,
                        reviewFocus: _reviewFocus,
                        isSaving: _savingReview,
                        onSave: () => _saveReview(entry),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
