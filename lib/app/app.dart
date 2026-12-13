import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';
import 'package:watchlog/features/account/state/auth_notifier.dart';
import 'package:watchlog/features/account/ui/login_screen.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/state/shows_notifier.dart';
import 'package:watchlog/features/shows/ui/shows_screen.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';
import 'package:watchlog/features/watchlist/ui/watchlist_screen.dart';

class WatchLogApp extends StatelessWidget {
  const WatchLogApp({
    required this.shows,
    required this.watchlist,
    required this.auth,
    required this.sessionExpired,
    super.key,
  });

  final ShowsRepository shows;
  final WatchlistRepository watchlist;
  final AuthRepository auth;
  final Listenable sessionExpired;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthNotifier>(
          create: (_) {
            final notifier = AuthNotifier(auth, sessionExpired: sessionExpired);
            unawaited(notifier.restore());
            return notifier;
          },
        ),
        ChangeNotifierProvider<ShowsNotifier>(
          create: (_) {
            final notifier = ShowsNotifier(shows);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider<WatchlistNotifier>(
          create: (_) {
            final notifier = WatchlistNotifier(watchlist);
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: MaterialApp(
        title: 'WatchLog',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return switch (context.watch<AuthNotifier>().status) {
      AuthStatus.unknown =>
        const Scaffold(body: Center(child: CircularProgressIndicator())),
      AuthStatus.signedOut => const LoginScreen(),
      AuthStatus.signedIn => const _HomeScreen(),
    };
  }
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen();

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.select<WatchlistNotifier, int>((n) => n.count);
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Shows' : 'My watchlist'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => unawaited(context.read<AuthNotifier>().signOut()),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [ShowsScreen(), WatchlistScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.search), label: 'Shows'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.bookmark)),
            label: 'Watchlist',
          ),
        ],
      ),
    );
  }
}
