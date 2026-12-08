import 'package:drift/drift.dart';

import 'database.dart';

/// One-shot reads for Progress and the weekly summary (06). Futures, not
/// streams: the providers re-run when the daily/set streams they watch change.
extension ProgressQueries on AppDatabase {
  /// Dates with a finished workout session or a logged run.
  Future<Set<String>> trainedDates() async => {
    for (final s in await (select(
      workoutSession,
    )..where((t) => t.finishedAt.isNotNull())).get())
      s.date,
    for (final r in await select(runLog).get()) r.date,
  };

  /// Oldest first.
  Future<List<PersonalBestData>> personalBests() =>
      (select(personalBest)..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .get();

  Future<List<PhotoSummaryData>> photoSummaries() =>
      (select(photoSummary)..orderBy([(t) => OrderingTerm.asc(t.date)])).get();

  Future<List<RunLogData>> runs() =>
      (select(runLog)..orderBy([(t) => OrderingTerm.asc(t.date)])).get();

  Future<int> cravingsResisted(String from, String to) async => (await (select(
    cravingLog,
  )..where((t) => t.date.isBetweenValues(from, to) & t.resisted)).get()).length;

  /// Newest week first.
  Future<List<WeeklySummaryData>> weeklySummaries() => (select(
    weeklySummary,
  )..orderBy([(t) => OrderingTerm.desc(t.week)])).get();
}
