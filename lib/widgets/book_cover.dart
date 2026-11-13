import 'package:flutter/material.dart';

import '../models/book.dart';

// A book cover with a consistent shape. Falls back to a tinted card with
// the title when Open Library has no cover. Reusable on any screen.
class BookCover extends StatelessWidget {
  final Book book;
  final double width;

  const BookCover({super.key, required this.book, this.width = 96});

  @override
  Widget build(BuildContext context) {
    final height = width * 1.5;
    final url = book.coverUrl(size: width > 120 ? 'L' : 'M');
    return ClipRRect(
      borderRadius: BorderRadius.circular(width * 0.06),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null
            ? _Fallback(book: book, width: width)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _Fallback(book: book, width: width),
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : ColoredBox(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest),
              ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  final Book book;
  final double width;
  const _Fallback({required this.book, required this.width});

  static const _tints = [
    Color(0xFF8B5E3C),
    Color(0xFF4F6D5A),
    Color(0xFF5B5F8F),
    Color(0xFF9A4D4D),
    Color(0xFF6E5A7E),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _tints[book.id.hashCode.abs() % _tints.length];
    return Container(
      color: color,
      padding: EdgeInsets.all(width * 0.1),
      alignment: Alignment.center,
      child: Text(
        book.title,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: (width * 0.12).clamp(9.0, 18.0),
          height: 1.2,
        ),
      ),
    );
  }
}
