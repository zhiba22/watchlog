import 'package:watchlog/features/watchlist/models/watch_entry.dart';


abstract interface class WatchlistRepository {
  Future<List<WatchEntry>> getAll();

  Future<WatchEntry> getById(String id);

  Future<WatchEntry> create(WatchEntry entry);

  Future<WatchEntry> update(WatchEntry entry);

  Future<void> delete(String id);
}
