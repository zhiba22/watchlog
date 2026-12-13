import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';
import 'package:watchlog/features/watchlist/ui/entry_form_dialog.dart';
import 'package:watchlog/features/watchlist/ui/outcome_snack.dart';

class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen(this.show, {super.key});

  final Show show;

  Future<void> _add(BuildContext context) async {
    final n = context.read<WatchlistNotifier>();
    final entry = await showDialog<WatchEntry>(
      context: context,
      builder: (_) => EntryFormDialog(show: show),
    );
    if (entry == null || !context.mounted) return;
    final outcome = await n.add(entry);
    if (context.mounted) showOutcome(context, n, outcome, 'Added to watchlist');
  }

  @override
  Widget build(BuildContext context) {
    final n = context.watch<WatchlistNotifier>();
    final onList = n.contains(show.id);
    final poster = show.image?.original ?? show.image?.medium;
    final schedule = show.schedule;
    final facts = [
      show.status,
      if (show.premiereYear != null) '${show.premiereYear}',
      if (show.network != null) show.network?.name ?? '',
      if (show.rating.average != null) '★ ${show.rating.average}',
    ].join(' · ');
    return Scaffold(
      appBar: AppBar(title: Text(show.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (poster != null)
          Center(
            child: Image.network(
              poster,
              height: 280,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 64),
            ),
          ),
        const SizedBox(height: 16),
        Text(show.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(facts),
        if (schedule.days.isNotEmpty)
          Text('Airs ${schedule.days.join(', ')} ${schedule.time}'.trim()),
        if (show.genres.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final g in show.genres) Chip(label: Text(g)),
          ]),
        ],
        const SizedBox(height: 12),
        Text(show.plainSummary.isEmpty
            ? 'No description.'
            : show.plainSummary),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: onList || n.busy || n.status != LoadStatus.loaded ? null : () => unawaited(_add(context)),
            icon: Icon(onList ? Icons.check : Icons.add),
            label: Text(onList
                ? 'On your watchlist'
                : n.status == LoadStatus.loaded
                    ? 'Add to watchlist'
                    : 'Watchlist not loaded'),
          ),
        ),
      ),
    );
  }
}
