import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/core/ui/error_view.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';
import 'package:watchlog/features/watchlist/ui/entry_form_dialog.dart';
import 'package:watchlog/features/watchlist/ui/outcome_snack.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<WatchlistNotifier>();
    switch (n.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.failed:
        return ErrorView(
          message: n.error?.message ?? 'Something went wrong',
          onRetry: () => unawaited(n.retry()),
        );
      case LoadStatus.loaded:
        final items = n.visibleItems;
        return Column(children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _chip('All', n.filter == null, () => n.setFilter(null)),
              for (final s in WatchStatus.values)
                _chip(s.label, n.filter == s, () => n.setFilter(s)),
            ]),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => n.load(refresh: true),
              child: items.isEmpty
                  ? ListView(children: [
                      Padding(
                        padding: const EdgeInsets.all(48),
                        child: Text(
                          n.isEmpty
                              ? 'Your watchlist is empty.\nFind a show in the Shows tab.'
                              : 'Nothing with this status.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ])
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) => _EntryTile(items[i]),
                    ),
            ),
          ),
        ]);
    }
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
        ),
      );
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.entry);

  final WatchEntry entry;

  Future<void> _edit(BuildContext context) async {
    final n = context.read<WatchlistNotifier>();
    final result = await showDialog<WatchEntry>(
      context: context,
      builder: (_) => EntryFormDialog(entry: entry),
    );
    if (result == null || !context.mounted) return;
    final outcome = await n.update(result);
    if (context.mounted) showOutcome(context, n, outcome, 'Saved');
  }

  Future<void> _nextEpisode(BuildContext context) async {
    final n = context.read<WatchlistNotifier>();
    final watched = entry.episodesWatched + 1;
    final total = entry.totalEpisodes;
    final done = total != null && watched >= total;
    final outcome = await n.update(entry.copyWith(
      episodesWatched: watched,
      status: done
          ? WatchStatus.completed
          : (entry.status == WatchStatus.planned ? WatchStatus.watching : null),
    ));
    if (context.mounted) showOutcome(context, n, outcome, 'Episode $watched');
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final id = entry.id;
    if (id == null) return false;
    final n = context.read<WatchlistNotifier>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${entry.showName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return false;
    final outcome = await n.delete(id);
    if (context.mounted) showOutcome(context, n, outcome, 'Removed');
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final total = entry.totalEpisodes;
    final progress = total == null
        ? '${entry.episodesWatched} watched'
        : '${entry.episodesWatched} / $total';
    final canAdvance = !entry.isFinished && entry.status != WatchStatus.dropped;
    return Dismissible(
      key: ValueKey(entry.id ?? 'show-${entry.showId}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete),
      ),
      child: ListTile(
        onTap: () => unawaited(_edit(context)),
        title: Text(entry.showName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${entry.status.label} · $progress · ${entry.platform}'),
            if (entry.progress != null) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(value: entry.progress),
            ],
          ],
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (entry.rating != null) ...[
            const Icon(Icons.star, size: 16, color: Colors.amber),
            Text('${entry.rating}'),
          ],
          if (canAdvance)
            IconButton(
              tooltip: 'Next episode',
              icon: const Icon(Icons.plus_one),
              onPressed: () => unawaited(_nextEpisode(context)),
            ),
        ]),
      ),
    );
  }
}
