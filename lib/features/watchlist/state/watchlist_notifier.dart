import 'package:flutter/foundation.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';
import 'package:watchlog/features/watchlist/state/action_outcome.dart';

/// State of the user's watchlist: the list, a status filter, and the
/// create / update / delete actions.
///
/// After every action the list shows the server's answer, not a local guess
/// (R23). While an action is in flight a second one is ignored (R26).
class WatchlistNotifier extends ChangeNotifier {
  WatchlistNotifier(this._repository);

  final WatchlistRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  List<WatchEntry> _items = const [];
  ApiException? _error;
  ApiException? _actionError;
  WatchStatus? _filter;
  bool _busy = false;
  int _ticket = 0;
  bool _disposed = false;

  LoadStatus get status => _status;

  /// All entries, in the order the server sent them.
  List<WatchEntry> get items => _items;
  ApiException? get error => _error;

  /// The error of the last create / update / delete, or null.
  ApiException? get actionError => _actionError;
  WatchStatus? get filter => _filter;

  /// True while a create / update / delete is in flight: disable the button.
  bool get busy => _busy;
  int get count => _items.length;
  bool get isEmpty => _status == LoadStatus.loaded && _items.isEmpty;

  /// The entries that match the filter. A new list; [items] is not changed.
  List<WatchEntry> get visibleItems {
    final current = _filter;
    if (current == null) return _items;
    return [
      for (final entry in _items)
        if (entry.status == current) entry,
    ];
  }

  /// True when this show is already on the watchlist.
  bool contains(int showId) => _items.any((entry) => entry.showId == showId);

  void setFilter(WatchStatus? value) {
    _filter = value;
    _notify();
  }

  Future<void> load({bool refresh = false}) async {
    final ticket = ++_ticket;
    if (!refresh) {
      _status = LoadStatus.loading;
      _error = null;
      _notify();
    }
    try {
      final all = await _repository.getAll();
      if (_isStale(ticket)) return;
      _items = List.unmodifiable(all);
      _error = null;
      _status = LoadStatus.loaded;
    } on ApiException catch (e) {
      if (_isStale(ticket)) return;
      _error = e;
      _status = LoadStatus.failed;
    }
    _notify();
  }

  Future<void> retry() => load();

  /// A show can be on the watchlist only once.
  Future<ActionOutcome> add(WatchEntry entry) async {
    if (_busy) return ActionOutcome.busy;
    if (contains(entry.showId)) return ActionOutcome.duplicate;
    return _run(() async {
      final saved = await _repository.create(entry);
      _items = List.unmodifiable([..._items, saved]);
    });
  }

  Future<ActionOutcome> update(WatchEntry entry) async {
    if (_busy) return ActionOutcome.busy;
    return _run(() async {
      final saved = await _repository.update(entry);
      _items = List.unmodifiable([
        for (final item in _items) item.id == saved.id ? saved : item,
      ]);
    });
  }

  Future<ActionOutcome> delete(String id) async {
    if (_busy) return ActionOutcome.busy;
    return _run(() async {
      await _repository.delete(id);
      _items = List.unmodifiable([
        for (final item in _items)
          if (item.id != id) item,
      ]);
    });
  }

  Future<ActionOutcome> _run(Future<void> Function() action) async {
    _busy = true;
    _actionError = null;
    _notify();
    try {
      await action();
      return ActionOutcome.done;
    } on ApiException catch (e) {
      _actionError = e;
      return ActionOutcome.failed;
    } finally {
      _busy = false;
      _notify();
    }
  }

  bool _isStale(int ticket) => _disposed || ticket != _ticket;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
