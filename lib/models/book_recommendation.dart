import 'book.dart';

class BookRecommendation {
  final Book book;

  // Overall match % from 0 to 100
  final int score;

  // Human readable string of reasons why the book was recommended
  final List<String> matchedReasons;

  const BookRecommendation({
    required this.book,
    required this.score,
    this.matchedReasons = const [],
  });
  
}