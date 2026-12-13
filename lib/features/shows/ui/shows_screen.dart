import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/core/ui/error_view.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/shows/state/shows_notifier.dart';
import 'package:watchlog/features/shows/ui/show_detail_screen.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';

class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) {
        unawaited(context.read<ShowsNotifier>().loadMore());
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.watch<ShowsNotifier>();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search shows',
            border: OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.search,
          onChanged: n.onQueryChanged,
          onSubmitted: (text) => unawaited(n.setQuery(text)),
        ),
      ),
      if (n.fromCache)
        MaterialBanner(
          content: Text('Offline: showing saved list'
              '${n.cachedAt == null ? '' : ' from ${_date(n.cachedAt)}'}'),
          actions: [
            TextButton(
                onPressed: () => unawaited(n.retry()),
                child: const Text('Retry')),
          ],
        ),
      Expanded(child: _body(context, n)),
    ]);
  }

  Widget _body(BuildContext context, ShowsNotifier n) {
    switch (n.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.failed:
        return ErrorView(
          message: n.error?.message ?? 'Something went wrong',
          onRetry: () => unawaited(n.retry()),
        );
      case LoadStatus.loaded:
        if (n.isEmpty) return const Center(child: Text('No shows found'));
        final hasFooter = n.isLoadingMore || n.loadMoreError != null;
        return RefreshIndicator(
          onRefresh: () => n.load(refresh: true),
          child: ListView.builder(
            controller: _scroll,
            itemCount: n.shows.length + (hasFooter ? 1 : 0),
            itemBuilder: (_, i) {
              if (i < n.shows.length) return _ShowTile(n.shows[i]);
              return n.loadMoreError == null
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : ListTile(
                      title: Text(n.loadMoreError?.message ?? 'Failed'),
                      trailing: TextButton(
                          onPressed: () => unawaited(n.loadMore()),
                          child: const Text('Retry')),
                    );
            },
          ),
        );
    }
  }

  static String _date(DateTime? d) {
    if (d == null) return '';
    final l = d.toLocal();
    return '${l.day.toString().padLeft(2, '0')}.${l.month.toString().padLeft(2, '0')}.${l.year}';
  }
}

class _ShowTile extends StatelessWidget {
  const _ShowTile(this.show);

  final Show show;

  @override
  Widget build(BuildContext context) {
    final onList = context.watch<WatchlistNotifier>().contains(show.id);
    final poster = show.image?.medium;
    final sub = [
      if (show.premiereYear != null) '${show.premiereYear}',
      if (show.network != null) show.network?.name ?? '',
      if (show.rating.average != null) '★ ${show.rating.average}',
    ].join(' · ');
    return ListTile(
      leading: SizedBox(
        width: 48,
        child: poster == null
            ? const Icon(Icons.tv)
            : Image.network(poster,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.tv)),
      ),
      title: Text(show.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(sub),
      trailing: onList ? const Icon(Icons.check_circle) : null,
      onTap: () => unawaited(Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => ShowDetailScreen(show)),
      )),
    );
  }
}
