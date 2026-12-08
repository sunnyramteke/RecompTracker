import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/clock.dart';
import '../core/range.dart';

part 'plan.freezed.dart';
part 'plan.g.dart';

// Models for plan.json (SPEC §4.2). `profile`, `milestones`, `photoBaseline`
// are kept raw: display-only until M4 needs them typed.

@freezed
abstract class Plan with _$Plan {
  const Plan._();
  const factory Plan({
    required Meta meta,
    @Default({}) Map<String, dynamic> profile,
    required List<Phase> phases,
    required List<int> deloadWeeks,
    @Default('') String deloadRule,
    required Map<String, Map<String, String>> schedule,
    @Default('') String scheduleNote,
    required Map<String, Workout> workouts,
    @Default([]) List<String> phase3Changes,
    required Running running,
    @Default([]) List<String> warmup,
    @Default([]) List<String> cooldown,
    @Default([]) List<String> dailyMobility,
    @Default([]) List<String> progressionRules,
    required List<NutritionTarget> nutritionTargets,
    required MaintenanceWeeks maintenanceWeeks,
    required DailyTargets dailyTargets,
    required Map<String, MealSlot> mealSlots,
    required Map<String, Food> foods,
    required Map<String, Map<String, List<String>>> mealPlan,
    required Map<String, Macros> mealPlanTotals,
    @Default([]) List<String> mealPlanWeek31Add,
    required List<Supplement> supplements,
    required Smoking smoking,
    required Tracking tracking,
    @Default([]) List<AdjustmentRule> adjustmentRules,
    @Default([]) List<Map<String, dynamic>> milestones,
    @Default({}) Map<String, dynamic> photoBaseline,
  }) = _Plan;

  factory Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

  DateTime get startDate => parseDate(meta.startDate);
}

@freezed
abstract class Meta with _$Meta {
  const factory Meta({required int version, required String startDate}) = _Meta;
  factory Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);
}

@freezed
abstract class Phase with _$Phase {
  const factory Phase({
    required int id,
    required String name,
    required Range weeks,
    required String start,
    required String end,
    String? entryCheck,
  }) = _Phase;
  factory Phase.fromJson(Map<String, dynamic> json) => _$PhaseFromJson(json);
}

@freezed
abstract class Workout with _$Workout {
  const factory Workout({
    required String name,
    required int phase,
    int? rounds,
    int? restBetweenRoundsSec,
    required List<Exercise> exercises,
  }) = _Workout;
  factory Workout.fromJson(Map<String, dynamic> json) =>
      _$WorkoutFromJson(json);
}

@freezed
abstract class Exercise with _$Exercise {
  const Exercise._();
  const factory Exercise({
    required String id,
    required String name,
    required int sets,
    int? repMin, // null = AMRAP; the cue says how many to leave in reserve
    int? repMax,
    @Default('reps') String unit, // reps | sec
    @Default(false) bool perSide,
    String? rpe, // raw, e.g. "7-8"
    int? restSec,
    @Default('') String cue,
    @Default([]) List<String> substitutes,
  }) = _Exercise;
  factory Exercise.fromJson(Map<String, dynamic> json) =>
      _$ExerciseFromJson(json);

  bool get isAmrap => repMax == null;
  Range? get rpeRange => rpe == null ? null : Range.fromJson(rpe!);

  /// e.g. "8–10", "20 s/side", "AMRAP".
  String get repsText => isAmrap
      ? 'AMRAP'
      : '${Range(repMin ?? repMax!, repMax!)}${unit == 'sec' ? ' s' : ''}${perSide ? '/side' : ''}';
}

@freezed
abstract class Running with _$Running {
  const factory Running({
    required List<RunBlock> phase1,
    @JsonKey(name: 'phase2_intervals') required List<RunBlock> phase2Intervals,
    @JsonKey(name: 'phase2_long') required List<RunBlock> phase2Long,
    required Map<String, String> phase3,
    @Default([]) List<RunTest> tests,
  }) = _Running;
  factory Running.fromJson(Map<String, dynamic> json) =>
      _$RunningFromJson(json);
}

@freezed
abstract class RunBlock with _$RunBlock {
  const factory RunBlock({
    required Range weeks,
    String? set,
    int? totalMin,
    Range? min,
  }) = _RunBlock;
  factory RunBlock.fromJson(Map<String, dynamic> json) =>
      _$RunBlockFromJson(json);
}

@freezed
abstract class RunTest with _$RunTest {
  const factory RunTest({required int week, required String target}) = _RunTest;
  factory RunTest.fromJson(Map<String, dynamic> json) =>
      _$RunTestFromJson(json);
}

@freezed
abstract class NutritionTarget with _$NutritionTarget {
  const factory NutritionTarget({
    required Range weeks,
    @Default('') String goal,
    required Range kcal,
    required Range proteinG,
    required Range fatG,
    required Range carbG,
    required Range fibreG,
  }) = _NutritionTarget;
  factory NutritionTarget.fromJson(Map<String, dynamic> json) =>
      _$NutritionTargetFromJson(json);
}

/// `weeks` is a list of individual week numbers, not a range (SPEC §13: week 14
/// is maintenance, week 15 is not).
@freezed
abstract class MaintenanceWeeks with _$MaintenanceWeeks {
  const factory MaintenanceWeeks({
    required List<int> weeks,
    required int kcal,
  }) = _MaintenanceWeeks;
  factory MaintenanceWeeks.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceWeeksFromJson(json);
}

@freezed
abstract class DailyTargets with _$DailyTargets {
  const factory DailyTargets({
    required double waterL,
    @Default(0) double waterExtraPerTrainingHourL,
    double? saltGMax,
    double? addedSugarGMax,
    required List<StepTarget> steps,
  }) = _DailyTargets;
  factory DailyTargets.fromJson(Map<String, dynamic> json) =>
      _$DailyTargetsFromJson(json);
}

@freezed
abstract class StepTarget with _$StepTarget {
  const factory StepTarget({required Range weeks, required int steps}) =
      _StepTarget;
  factory StepTarget.fromJson(Map<String, dynamic> json) =>
      _$StepTargetFromJson(json);
}

@freezed
abstract class MealSlot with _$MealSlot {
  const factory MealSlot({required String time}) = _MealSlot;
  factory MealSlot.fromJson(Map<String, dynamic> json) =>
      _$MealSlotFromJson(json);
}

@freezed
abstract class Food with _$Food {
  const factory Food({
    required String name,
    required double kcal,
    required double proteinG,
    required double carbG,
    required double fatG,
    required double fibreG,
  }) = _Food;
  factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);
}

@freezed
abstract class Macros with _$Macros {
  const factory Macros({
    required double kcal,
    required double proteinG,
    required double carbG,
    required double fatG,
    required double fibreG,
  }) = _Macros;
  factory Macros.fromJson(Map<String, dynamic> json) => _$MacrosFromJson(json);
}

@freezed
abstract class Supplement with _$Supplement {
  const factory Supplement({
    required String id,
    required String name,
    required String dose,
    String? timing,
    int? startWeek,
    String? condition,
    String? cycle,
    @Default([]) List<String> stopIf,
    bool? optional,
    String? note,
  }) = _Supplement;
  factory Supplement.fromJson(Map<String, dynamic> json) =>
      _$SupplementFromJson(json);
}

@freezed
abstract class Smoking with _$Smoking {
  const factory Smoking({
    required int baselinePerDay,
    required String quitDate,
    required String quitline,
  }) = _Smoking;
  factory Smoking.fromJson(Map<String, dynamic> json) =>
      _$SmokingFromJson(json);
}

@freezed
abstract class Tracking with _$Tracking {
  const factory Tracking({
    required int checkInEveryDays,
    required PhotoAnalysis photoAnalysis,
  }) = _Tracking;
  factory Tracking.fromJson(Map<String, dynamic> json) =>
      _$TrackingFromJson(json);
}

@freezed
abstract class PhotoAnalysis with _$PhotoAnalysis {
  const factory PhotoAnalysis({
    required String next,
    @Default('') String storeLine,
  }) = _PhotoAnalysis;
  factory PhotoAnalysis.fromJson(Map<String, dynamic> json) =>
      _$PhotoAnalysisFromJson(json);
}

@freezed
abstract class AdjustmentRule with _$AdjustmentRule {
  const factory AdjustmentRule({
    String? phase,
    @JsonKey(name: 'if') required String condition,
    @JsonKey(name: 'then') required String action,
  }) = _AdjustmentRule;
  factory AdjustmentRule.fromJson(Map<String, dynamic> json) =>
      _$AdjustmentRuleFromJson(json);
}
