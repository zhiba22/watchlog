import 'package:flutter/material.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';


class EntryFormDialog extends StatefulWidget {
  const EntryFormDialog({this.entry, this.show, super.key});

  final WatchEntry? entry;
  final Show? show;

  @override
  State<EntryFormDialog> createState() => _EntryFormDialogState();
}

class _EntryFormDialogState extends State<EntryFormDialog> {
  final _key = GlobalKey<FormState>();
  late WatchStatus _status = widget.entry?.status ?? WatchStatus.planned;
  late final _watched =
      TextEditingController(text: '${widget.entry?.episodesWatched ?? 0}');
  late final _total = TextEditingController(
      text: widget.entry?.totalEpisodes?.toString() ?? '');
  late final _rating =
      TextEditingController(text: widget.entry?.rating?.toString() ?? '');
  late final _platform = TextEditingController(
      text: widget.entry?.platform ?? widget.show?.network?.name ?? '');
  late final _review = TextEditingController(text: widget.entry?.review ?? '');

  @override
  void dispose() {
    for (final c in [_watched, _total, _rating, _platform, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _watchedError(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return n == null || n < 0 ? 'Whole number, 0 or more' : null;
  }

  String? _totalError(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    if (n == null || n <= 0) return 'Whole number above 0';
    final watched = int.tryParse(_watched.text.trim()) ?? 0;
    return n < watched ? 'Less than watched' : null;
  }

  String? _ratingError(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return null;
    final n = double.tryParse(text);
    return n == null || n < 0 || n > 10 ? 'From 0 to 10' : null;
  }

  void _submit() {
    if (_key.currentState?.validate() != true) return;
    final watched = int.tryParse(_watched.text.trim()) ?? 0;
    final total = int.tryParse(_total.text.trim());
    final rating = double.tryParse(_rating.text.trim());
    final review = _review.text.trim();
    final platform = _platform.text.trim();
    final base = widget.entry;
    final show = widget.show;
    final WatchEntry result;
    if (base != null) {
      result = base.copyWith(
        status: _status,
        episodesWatched: watched,
        platform: platform,
        totalEpisodes: () => total,
        rating: () => rating,
        review: () => review.isEmpty ? null : review,
      );
    } else if (show != null) {
      result = WatchEntry(
        showId: show.id,
        showName: show.name,
        status: _status,
        episodesWatched: watched,
        totalEpisodes: total,
        rating: rating,
        review: review.isEmpty ? null : review,
        platform: platform,
        startedAt: DateTime.now(),
      );
    } else {
      return;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.entry?.showName ?? widget.show?.name ?? 'Entry';
    return AlertDialog(
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      content: SingleChildScrollView(
        child: Form(
          key: _key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<WatchStatus>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in WatchStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) => setState(() => _status = s ?? _status),
              ),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _watched,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Watched'),
                    validator: _watchedError,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _total,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Total'),
                    validator: _totalError,
                  ),
                ),
              ]),
              TextFormField(
                controller: _rating,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Rating (0-10)'),
                validator: _ratingError,
              ),
              TextFormField(
                controller: _platform,
                decoration: const InputDecoration(labelText: 'Platform'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a platform' : null,
              ),
              TextFormField(
                controller: _review,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Review'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
