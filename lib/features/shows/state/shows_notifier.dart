import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/models/show.dart';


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


  int _ticket = 0;
  bool _disposed = false;
  Timer? _debounce;

  LoadStatus get status => _status;
  List<Show> get shows => _shows;
  ApiException? get error => _error;
  ApiException? get loadMoreError => _loadMoreError;

  bool get fromCache => _fromCache;
  DateTime? get cachedAt => _cachedAt;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;
  String get query => _query;

  bool get isEmpty => _status == LoadStatus.loaded && _shows.isEmpty;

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

  void onQueryChanged(String text) {
    _debounce?.cancel();
    final trimmed = text.trim();
    if (trimmed == _query) return;
    _debounce = Timer(_debounceDuration, () {
      unawaited(setQuery(trimmed));
    });
  }

  Future<void> setQuery(String text) {
    _debounce?.cancel();
    _query = text.trim();
    return load();
  }

  bool _isStale(int ticket) => _disposed || ticket != _ticket;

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
