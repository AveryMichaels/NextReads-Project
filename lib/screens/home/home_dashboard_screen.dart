import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../models/shelf_entry.dart';
import '../../services/library_service.dart';
import 'widgets/book_row.dart';
import 'widgets/currently_reading_row.dart';
import 'widgets/dashboard_section.dart';
import 'widgets/shelf_stats_row.dart';

// Home dashboard

// Shows the signed in user's shelves and a search entry point.
// Navigates to other screens only through AppNav
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  late final Stream<List<ShelfEntry>> _library;

  @override
  void initState() {
    super.initState();
    _library = LibraryService.instance.watchLibrary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NextReads',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Search books',
            icon: const Icon(Icons.search),
            onPressed: () => AppNav.openSearch(context),
          ),
          _AccountMenu(),
        ],
      ),
      body: StreamBuilder<List<ShelfEntry>>(
        stream: _library,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorView(
              message: "Couldn't load your library.\n${snapshot.error}",
            );
          }
          final loading = !snapshot.hasData;
          final entries = snapshot.data ?? const <ShelfEntry>[];
          return _DashboardBody(entries: entries, loading: loading);
        },
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final List<ShelfEntry> entries;
  final bool loading;

  const _DashboardBody({required this.entries, required this.loading});

  List<ShelfEntry> _on(ShelfStatus s) =>
      entries.where((e) => e.status == s).toList();

  @override
  Widget build(BuildContext context) {
    final reading = _on(ShelfStatus.currentlyReading);
    final wantToRead = _on(ShelfStatus.wantToRead);
    final read = _on(ShelfStatus.read);
    final statusById = {for (final e in entries) e.book.id: e.status};

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _Greeting(readThisYear: _finishedThisYear(read)),
        const _SearchBarButton(),
        const SizedBox(height: 16),
        ShelfStatsRow(
          counts: {
            ShelfStatus.read: read.length,
            ShelfStatus.currentlyReading: reading.length,
            ShelfStatus.wantToRead: wantToRead.length,
          },
          loading: loading,
        ),

        // Currently reading 
        DashboardSection(
          title: 'Currently reading',
          onSeeAll: reading.isEmpty
              ? null
              : () => AppNav.openShelf(context, ShelfStatus.currentlyReading),
          child: loading
              ? const SectionLoading(height: 148)
              : reading.isEmpty
                  ? EmptySectionCard(
                      icon: Icons.auto_stories_outlined,
                      message: 'Nothing on the go. Find a book to start.',
                      actionLabel: 'Search books',
                      onAction: () => AppNav.openSearch(context),
                    )
                  : CurrentlyReadingRow(entries: reading),
        ),

        // Want to read
        DashboardSection(
          title: 'Want to read',
          onSeeAll: wantToRead.isEmpty
              ? null
              : () => AppNav.openShelf(context, ShelfStatus.wantToRead),
          child: Column(
            children: [
              // Quiz banner sits below the empty card, but above the books.
              if (loading) ...[
                const _QuizBanner(),
                const SectionLoading(height: 200),
              ] else if (wantToRead.isEmpty) ...[
                EmptySectionCard(
                  icon: Icons.bookmark_add_outlined,
                  message: 'Save books you want to read next.',
                  actionLabel: 'Search books',
                  onAction: () => AppNav.openSearch(context),
                ),
                const SizedBox(height: 12),
                const _QuizBanner(),
              ] else ...[
                const _QuizBanner(),
                BookRow(
                  books: wantToRead.map((e) => e.book).toList(),
                  statusById: statusById,
                ),
              ],
            ],
          ),
        ),

        // Read
        DashboardSection(
          title: 'Read',
          onSeeAll: read.isEmpty
              ? null
              : () => AppNav.openShelf(context, ShelfStatus.read),
          child: loading
              ? const SectionLoading(height: 200)
              : read.isEmpty
                  ? EmptySectionCard(
                      icon: Icons.emoji_events_outlined,
                      message: reading.isEmpty
                          ? 'Books you finish will show up here.'
                          : 'No finished books yet. Mark one as read when '
                              'you reach the last page.',
                    )
                  : BookRow(
                      books: _recentlyFinished(read).map((e) => e.book).toList(),
                      statusById: statusById,
                    ),
        ),

      ],
    );
  }

  static int _finishedThisYear(List<ShelfEntry> read) {
    final year = DateTime.now().year;
    return read.where((e) => (e.finishedAt ?? DateTime.now()).year == year).length;
  }

  static List<ShelfEntry> _recentlyFinished(List<ShelfEntry> read) {
    final sorted = [...read]..sort((a, b) =>
        (b.finishedAt ?? DateTime.now()).compareTo(a.finishedAt ?? DateTime.now()));
    return sorted.take(10).toList();
  }
}

class _Greeting extends StatelessWidget {
  final int readThisYear;
  const _Greeting({required this.readThisYear});

  String get _timeOfDay {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String? get _firstName {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name.split(' ').first;
    final email = user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = _firstName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name == null ? '$_timeOfDay!' : '$_timeOfDay, $name',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            readThisYear == 0
                ? 'What are you reading next?'
                : "You've finished $readThisYear "
                    "book${readThisYear == 1 ? '' : 's'} this year.",
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SearchBarButton extends StatelessWidget {
  const _SearchBarButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.white,
        shape: StadiumBorder(
            side: BorderSide(color: theme.colorScheme.outlineVariant)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => AppNav.openSearch(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Text(
                  'Search by title, author, or keyword',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizBanner extends StatelessWidget {
  const _QuizBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: Color.lerp(scheme.primaryContainer, scheme.inversePrimary, 0.5)!,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => AppNav.openQuiz(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.psychology_alt_outlined,
                    color: scheme.onPrimaryContainer, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Can\'t decide?',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer)),
                      Text('Take the quiz to find your next read.',
                          style: TextStyle(color: scheme.onPrimaryContainer)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Account',
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (value) {
        if (value == 'profile') AppNav.openProfile(context);
        if (value == 'signout') FirebaseAuth.instance.signOut();
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'profile',
          child: ListTile(
              leading: Icon(Icons.person_outline), title: Text('Profile')),
        ),
        PopupMenuItem(
          value: 'signout',
          child: ListTile(leading: Icon(Icons.logout), title: Text('Sign out')),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 80),
          Icon(Icons.error_outline,
              size: 48, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      );
}
