import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// State of the shows list: browsing pages of the catalogue or searching it.
///
/// It owns loading / error / items (R17), takes its repository through the
/// constructor and knows nothing about widgets, navigation or SnackBars.
class ShowsNotifier extends ChangeNotifier {
  ShowsNotifier(
    this._repository, {
    Duration debounce = const Duration(milliseconds: 400),
  }) : _debounceDuration = debounce;

  final ShowsRepository _repository;
  final Duration _debounceDuration;

  LoadStatus _status = LoadStatus.loading;
  List<Show> _shows = const [];
  ApiException? _error;
  ApiException? _loadMoreError;
  bool _fromCache = false;
  DateTime? _cachedAt;
  bool _hasMore = false;
  bool _loadingMore = false;
  String _query = '';
  int _page = 0;

  /// Every `load` takes a ticket. A late answer whose ticket is no longer the
  /// current one is ignored, so an old search cannot overwrite a newer one.
  int _ticket = 0;
  bool _disposed = false;
  Timer? _debounce;

  LoadStatus get status => _status;
  List<Show> get shows => _shows;
  ApiException? get error => _error;
  ApiException? get loadMoreError => _loadMoreError;

  /// True when the list on screen is the cached one: show the stale banner.
  bool get fromCache => _fromCache;
  DateTime? get cachedAt => _cachedAt;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;
  String get query => _query;

  /// The "empty" state: loaded, but nothing to show.
  bool get isEmpty => _status == LoadStatus.loaded && _shows.isEmpty;

  /// Loads the first page (or the search results). With [refresh] the old list
  /// stays visible until the answer arrives, as pull-to-refresh expects.
  Future<void> load({bool refresh = false}) async {
    final ticket = ++_ticket;
    _loadingMore = false;
    _loadMoreError = null;
    if (!refresh) {
      _status = LoadStatus.loading;
      _error = null;
      _notify();
    }
    try {
      final result = _query.isEmpty
          ? await _repository.getPage(0)
          : await _repository.search(_query);
      if (_isStale(ticket)) return;
      _shows = List.unmodifiable(result.shows);
      _fromCache = result.fromCache;
      _cachedAt = result.cachedAt;
      _page = 0;
      _hasMore = _query.isEmpty && result.hasMore && !result.fromCache;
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

  /// Appends the next page of the catalogue (infinite scroll).
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _status != LoadStatus.loaded) return;
    final ticket = _ticket;
    _loadingMore = true;
    _loadMoreError = null;
    _notify();
    try {
      final result = await _repository.getPage(_page + 1);
      if (_isStale(ticket)) return;
      _page += 1;
      _shows = List.unmodifiable([..._shows, ...result.shows]);
      _hasMore = result.hasMore;
    } on ApiException catch (e) {
      if (_isStale(ticket)) return;
      _loadMoreError = e;
    }
    _loadingMore = false;
    _notify();
  }

  /// Search as you type: waits until the user stops typing, then searches.
  void onQueryChanged(String text) {
    _debounce?.cancel();
    final trimmed = text.trim();
    if (trimmed == _query) return;
    _debounce = Timer(_debounceDuration, () {
      unawaited(setQuery(trimmed));
    });
  }

  /// Searches now (keyboard "Done"). An empty text goes back to browsing.
  Future<void> setQuery(String text) {
    _debounce?.cancel();
    _query = text.trim();
    return load();
  }

  bool _isStale(int ticket) => _disposed || ticket != _ticket;

  /// Never notifies after dispose: leaving the screen during a request keeps
  /// the console clean (R12).
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
