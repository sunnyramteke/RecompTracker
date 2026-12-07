import '../core/clock.dart';
import '../plan/plan.dart';

enum PlanStatus { beforeStart, active, complete }

/// Where a calendar date falls in the plan (SPEC §5.1, §5.7 dates).
class PlanDay {
  const PlanDay({
    required this.date,
    required this.status,
    required this.week,
    required this.phase,
    required this.phaseWeek,
    required this.isDeload,
    required this.isCheckInDay,
    required this.isPhotoDay,
  });

  final DateTime date;
  final PlanStatus status;
  final int week;
  final Phase? phase; // null unless active
  final int phaseWeek;
  final bool isDeload;
  final bool isCheckInDay;
  final bool isPhotoDay;

  String get weekday => weekdayShort[date.weekday - 1];
}

const photoEveryDays =
    56; // tracking.photoAnalysis.every is free text: "8 weeks"

/// [date] is a plan calendar date (see `planDateOf`).
PlanDay planDay(Plan plan, DateTime date) {
  final days = date.difference(plan.startDate).inDays;
  final week = (days / 7).floor() + 1;
  final phase = days < 0
      ? null
      : plan.phases.where((p) => p.weeks.contains(week)).firstOrNull;
  final status = days < 0
      ? PlanStatus.beforeStart
      : phase == null
      ? PlanStatus.complete
      : PlanStatus.active;
  final photoDays = date
      .difference(parseDate(plan.tracking.photoAnalysis.next))
      .inDays;

  return PlanDay(
    date: date,
    status: status,
    week: week,
    phase: phase,
    phaseWeek: phase == null ? 0 : week - phase.weeks.min.toInt() + 1,
    isDeload: phase != null && plan.deloadWeeks.contains(week),
    isCheckInDay: days >= 0 && (days + 1) % plan.tracking.checkInEveryDays == 0,
    isPhotoDay: photoDays >= 0 && photoDays % photoEveryDays == 0,
  );
}
