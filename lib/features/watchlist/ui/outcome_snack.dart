import 'package:flutter/material.dart';
import 'package:watchlog/features/watchlist/state/action_outcome.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';

void showOutcome(
  BuildContext context,
  WatchlistNotifier notifier,
  ActionOutcome outcome,
  String doneText,
) {
  final text = switch (outcome) {
    ActionOutcome.done => doneText,
    ActionOutcome.duplicate => 'Already on your watchlist',
    ActionOutcome.failed =>
      notifier.actionError?.message ?? 'Something went wrong',
    ActionOutcome.busy => 'Please wait...',
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
