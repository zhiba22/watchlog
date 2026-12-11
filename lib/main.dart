import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/env.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/core/storage/flutter_secure_store.dart';
import 'package:watchlog/core/storage/memory_secure_store.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';
import 'package:watchlog/features/account/data/fake_auth_repository.dart';
import 'package:watchlog/features/account/data/http_auth_repository.dart';
import 'package:watchlog/features/shows/data/fake_shows_repository.dart';
import 'package:watchlog/features/shows/data/file_shows_cache.dart';
import 'package:watchlog/features/shows/data/http_shows_repository.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/state/shows_notifier.dart';
import 'package:watchlog/features/stats/data/stats_repository.dart';
import 'package:watchlog/features/stats/data/watchlist_stats_repository.dart';
import 'package:watchlog/features/stats/state/stats_notifier.dart';
import 'package:watchlog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/data/http_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';

/// The composition root (R19): the only file that names an `Http...` class.
/// `--dart-define=USE_FAKES=true` runs the whole app without a network.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ShowsRepository shows;
  final WatchlistRepository watchlist;
  final AuthRepository auth;

  if (Env.useFakes) {
    shows = FakeShowsRepository();
    watchlist = FakeWatchlistRepository();
    auth = FakeAuthRepository(MemorySecureStore());
  } else {
    final store = FlutterSecureStore();
    final documents = await getApplicationDocumentsDirectory();
    shows = HttpShowsRepository(
      ApiClient.standard(host: Env.tvmazeHost),
      FileShowsCache(documents),
    );
    watchlist = HttpWatchlistRepository(
      ApiClient.standard(
        host: Env.mockHost,
        basePath: Env.mockBasePath,
        store: store,
      ),
    );
    auth = HttpAuthRepository(ApiClient.standard(host: Env.authHost), store);
  }

  // Statistics have no server of their own: they are computed from the
  // watchlist, real or fake, so this line is the same in both modes.
  final StatsRepository stats = WatchlistStatsRepository(watchlist);

  runApp(
    WatchLogApp(
      shows: shows,
      watchlist: watchlist,
      stats: stats,
      auth: auth,
    ),
  );
}

/// Skeleton app: wires the repositories into the notifiers and shows the state
/// of the first list. The real screens come next.
class WatchLogApp extends StatelessWidget {
  const WatchLogApp({
    required this.shows,
    required this.watchlist,
    required this.stats,
    required this.auth,
    super.key,
  });

  final ShowsRepository shows;
  final WatchlistRepository watchlist;
  final StatsRepository stats;
  final AuthRepository auth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: auth),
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
        ChangeNotifierProvider<StatsNotifier>(
          create: (_) {
            final notifier = StatsNotifier(stats);
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: MaterialApp(
        title: 'WatchLog',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: Builder(
          builder: (context) {
            final notifier = context.watch<ShowsNotifier>();
            final suffix = notifier.fromCache ? ' (from cache)' : '';
            final text = switch (notifier.status) {
              LoadStatus.loading => 'Loading...',
              LoadStatus.failed =>
                notifier.error?.message ?? 'Something went wrong',
              LoadStatus.loaded => '${notifier.shows.length} shows$suffix',
            };
            return Scaffold(
              appBar: AppBar(title: const Text('WatchLog')),
              body: Center(child: Text(text)),
            );
          },
        ),
      ),
    );
  }
}
