import 'package:flutter/foundation.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/stats/data/stats_repository.dart';
import 'package:watchlog/features/stats/models/watch_stats.dart';

/// State of the statistics screen: loading / loaded / failed (R17).
/// It takes its repository through the constructor and knows nothing about
/// widgets or navigation.
class StatsNotifier extends ChangeNotifier {
  StatsNotifier(this._repository);

  final StatsRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  WatchStats? _stats;
  ApiException? _error;
  int _ticket = 0;
  bool _disposed = false;

  LoadStatus get status => _status;

  /// The last numbers that loaded, or null before the first success.
  WatchStats? get stats => _stats;
  ApiException? get error => _error;

  /// The "empty" state: loaded, but the watchlist has no entries.
  bool get isEmpty => _status == LoadStatus.loaded && (_stats?.isEmpty ?? true);

  /// With [refresh] the old numbers stay visible until the new ones arrive.
  Future<void> load({bool refresh = false}) async {
    final ticket = ++_ticket;
    if (!refresh) {
      _status = LoadStatus.loading;
      _error = null;
      _notify();
    }
    try {
      final result = await _repository.load();
      if (_isStale(ticket)) return;
      _stats = result;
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

  bool _isStale(int ticket) => _disposed || ticket != _ticket;

  /// Never notifies after dispose: leaving the screen mid-request keeps the
  /// console clean (R12).
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
