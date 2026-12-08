import 'package:watchlog/features/watchlist/models/watch_entry.dart';

/// The user's own collection (CRUD backend). Every method throws only
/// `ApiException` subclasses.
abstract interface class WatchlistRepository {
  Future<List<WatchEntry>> getAll();

  Future<WatchEntry> getById(String id);

  /// Returns the entry as the server saved it, with its new id.
  Future<WatchEntry> create(WatchEntry entry);

  Future<WatchEntry> update(WatchEntry entry);

  Future<void> delete(String id);
}
