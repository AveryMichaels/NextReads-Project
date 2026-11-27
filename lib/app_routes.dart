import 'package:flutter/material.dart';

import 'models/book.dart';
import 'models/shelf_entry.dart';
import 'screens/placeholders/placeholder_screens.dart';
import 'screens/search/book_search_screen.dart';
import 'screens/shelf/shelf_screen.dart';
import 'screens/login/login_screen.dart';

// ===========================================================================
//  NAVIGATION CLASS
// ===========================================================================

// To plug in your screen: find its placeholder in onGenerateRoute and
// replace the placeholder with your widget. Nothing else needs to change.
class AppRoutes {
  static const search = '/search'; // COMPLETED
  static const shelf = '/shelf'; // COMPLETED
  static const login = '/login'; // COMPLETED
  static const bookInfo = '/book'; // TODO: REPLACE WITH REAL SCREEN
  static const quiz = '/quiz'; // TODO: REPLACE WITH REAL SCREEN
  static const profile = '/profile'; // TODO: REPLACE WITH REAL SCREEN 
                                     // (this one is probably an "ambitious goal" for the app, 
                                     // so it can either be replaced with the real screen 
                                     // or removed if we run out of time)

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case search:
        return _page(settings, const BookSearchScreen());

      case shelf:
        return _page(settings, ShelfScreen(status: args as ShelfStatus));
      
      case login:
        return _page(settings, const LoginScreen());

      case bookInfo:
        // Argument: a [Book]. To get the user's status/progress/review for it:
        //   LibraryService.instance.watchEntry(book.id)
        // Description & genres from Open Library:
        //   OpenLibraryService.instance.workDetails(book.id)
        final book = args as Book;
        // TODO: return _page(settings, BookInfoScreen(book: book));
        return _page(settings, BookInfoPlaceholder(book: book));

      case quiz:
        // Argument: none. The Want-to-read list:
        //   LibraryService.instance.watchShelf(ShelfStatus.wantToRead)
        // TODO: return _page(settings, const QuizScreen());
        return _page(settings, const QuizPlaceholder());

      case profile:
        // TODO: return _page(settings, const ProfileScreen());
        return _page(settings, const ProfilePlaceholder());
    }
    return null;
  }

  static MaterialPageRoute<dynamic> _page(RouteSettings s, Widget child) =>
      MaterialPageRoute(settings: s, builder: (_) => child);
}

// Typed navigation helpers. Use these instead of raw route strings.
class AppNav {
  static Future<void> openSearch(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.search);

  static Future<void> openShelf(BuildContext context, ShelfStatus status) =>
      Navigator.pushNamed(context, AppRoutes.shelf, arguments: status);

  static Future<void> openLogin(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.login);

  static Future<void> openBookInfo(BuildContext context, Book book) =>
      Navigator.pushNamed(context, AppRoutes.bookInfo, arguments: book);

  static Future<void> openQuiz(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.quiz);

  static Future<void> openProfile(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.profile);
}
