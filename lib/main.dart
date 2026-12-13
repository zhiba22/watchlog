import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:watchlog/app/app.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/env.dart';
import 'package:watchlog/core/storage/flutter_secure_store.dart';
import 'package:watchlog/core/storage/memory_secure_store.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';
import 'package:watchlog/features/account/data/fake_auth_repository.dart';
import 'package:watchlog/features/account/data/http_auth_repository.dart';
import 'package:watchlog/features/shows/data/fake_shows_repository.dart';
import 'package:watchlog/features/shows/data/file_shows_cache.dart';
import 'package:watchlog/features/shows/data/http_shows_repository.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/data/http_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';

/// `--dart-define=USE_FAKES=true`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionExpired = ValueNotifier<int>(0);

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
        onUnauthorized: () => sessionExpired.value++,
      ),
    );
    auth = HttpAuthRepository(ApiClient.standard(host: Env.authHost), store);
  }

  runApp(WatchLogApp(
    shows: shows,
    watchlist: watchlist,
    auth: auth,
    sessionExpired: sessionExpired,
  ));
}
