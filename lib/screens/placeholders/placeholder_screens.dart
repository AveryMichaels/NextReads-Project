import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../widgets/book_cover.dart';

// Spot for placeholder screens not completed yet, so the dashboard can be
// run and tested before those screens exist. Delete each one once
// the real screen is wired up in app_routes.dart and main.dart.

class _Placeholder extends StatelessWidget {
  final String title;
  final String owner;
  final List<Widget> children;

  const _Placeholder({
    required this.title,
    required this.owner,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...children,
              const SizedBox(height: 16),
              Text('Placeholder: $owner', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

// BOOK INFO PLACEHOLDER
class BookInfoPlaceholder extends StatelessWidget {
  final Book book;
  const BookInfoPlaceholder({super.key, required this.book});

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: book.title,
    owner: 'Book Info page',
    children: [
      BookCover(book: book, width: 120),
      const SizedBox(height: 12),
      Text(
        book.title,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Text(book.authorText),
    ],
  );
}

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.construction_outlined,
                  size: 44,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Under construction',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'We’re putting the finishing touches on your profile. '
                'Check back soon!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// LOGIN/REGISTRATION PLACEHOLDER
// Temporary login functionality so the dashboard can be tested before the real login screen
// exists. Uses anonymous sign in, replace with email/password or Google sign in later.
class LoginPlaceholder extends StatefulWidget {
  const LoginPlaceholder({super.key});
  @override
  State<LoginPlaceholder> createState() => _LoginPlaceholderState();
}

class _LoginPlaceholderState extends State<LoginPlaceholder> {
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _Placeholder(
    title: 'NextReads',
    owner: 'Login / Registration',
    children: [
      FilledButton.icon(
        onPressed: _busy ? null : _signIn,
        icon: const Icon(Icons.login),
        label: Text(_busy ? 'Signing in…' : 'Temp Sign in'),
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(
          _error!,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
    ],
  );
}
