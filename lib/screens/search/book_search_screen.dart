import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../models/book.dart';
import '../../models/shelf_entry.dart';
import '../../services/library_service.dart';
import '../../services/open_library_service.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/shelf_picker_sheet.dart';

// Search Open Library from the dashboard

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  static const _suggestions = [
    'Fantasy',
    'Mystery',
    'Romance',
    'Science fiction',
    'Classics',
  ];

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late final Stream<List<ShelfEntry>> _library;
  Timer? _debounce;

  String _query = '';
  int _requestId = 0;
  List<Book> _results = [];
  int _page = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _library = LibraryService.instance.watchLibrary();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(text));
  }

  Future<void> _search(String text) async {
    final query = text.trim();
    final id = ++_requestId;
    setState(() {
      _query = query;
      _error = null;
      _loading = query.isNotEmpty;
      if (query.isEmpty) {
        _results = [];
        _hasMore = false;
      }
    });
    if (query.isEmpty) return;

    try {
      final page = await OpenLibraryService.instance.search(query);
      if (!mounted || id != _requestId) return;
      setState(() {
        _results = page.books;
        _page = 1;
        _hasMore = page.hasMore;
        _loading = false;
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loading || _loadingMore) return;
    final id = _requestId;
    setState(() => _loadingMore = true);
    try {
      final page =
          await OpenLibraryService.instance.search(_query, page: _page + 1);
      if (!mounted || id != _requestId) return;
      final seen = _results.map((b) => b.id).toSet();
      setState(() {
        _results = [
          ..._results,
          ...page.books.where((b) => seen.add(b.id)),
        ];
        _page = page.page;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Quietly stop paging
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _useSuggestion(String s) {
    _controller.text = s;
    _controller.selection = TextSelection.collapsed(offset: s.length);
    _debounce?.cancel();
    _search(s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (t) {
              _debounce?.cancel();
              _search(t);
            },
            decoration: InputDecoration(
              hintText: 'Title, author, or keyword',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (_, value, __) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _search('');
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<ShelfEntry>>(
        stream: _library,
        builder: (context, snap) {
          final statusById = {
            for (final e in snap.data ?? const <ShelfEntry>[])
              e.book.id: e.status,
          };
          return _buildBody(statusById);
        },
      ),
    );
  }

  Widget _buildBody(Map<String, ShelfStatus> statusById) {
    final theme = Theme.of(context);

    if (_query.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Try searching for', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text(s),
                  backgroundColor: Colors.white,
                  onPressed: () => _useSuggestion(s),
                ),
            ],
          ),
        ],
      );
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        text: _error!,
        action: FilledButton.tonal(
          onPressed: () => _search(_query),
          child: const Text('Retry'),
        ),
      );
    }
    if (_results.isEmpty) {
      return _Message(
        icon: Icons.search_off,
        text: 'No books found for “$_query”.',
      );
    }

    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _results.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 88),
      itemBuilder: (context, i) {
        if (i >= _results.length) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final book = _results[i];
        return SearchResultTile(book: book, status: statusById[book.id]);
      },
    );
  }
}

// One search result row. Public so it can be reused 
class SearchResultTile extends StatelessWidget {
  final Book book;
  final ShelfStatus? status;

  const SearchResultTile({super.key, required this.book, this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = [
      book.authorText,
      if (book.firstPublishYear != null) '${book.firstPublishYear}',
    ].join(' · ');

    return InkWell(
      onTap: () => AppNav.openBookInfo(context, book),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            BookCover(book: book, width: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            status == null
                ? IconButton.filledTonal(
                    tooltip: 'Add to library',
                    icon: const Icon(Icons.add),
                    onPressed: () => showShelfPicker(context, book),
                  )
                : ActionChip(
                    avatar: Icon(shelfIcon(status!), size: 16),
                    label: Text(status!.label),
                    onPressed: () =>
                        showShelfPicker(context, book, current: status),
                  ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;
  const _Message({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              Text(text, textAlign: TextAlign.center),
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      );
}
