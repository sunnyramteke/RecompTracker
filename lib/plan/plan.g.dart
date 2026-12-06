// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Plan _$PlanFromJson(Map<String, dynamic> json) => _Plan(
  meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
  profile: json['profile'] as Map<String, dynamic>? ?? const {},
  phases: (json['phases'] as List<dynamic>)
      .map((e) => Phase.fromJson(e as Map<String, dynamic>))
      .toList(),
  deloadWeeks: (json['deloadWeeks'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  deloadRule: json['deloadRule'] as String? ?? '',
  schedule: (json['schedule'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Map<String, String>.from(e as Map)),
  ),
  scheduleNote: json['scheduleNote'] as String? ?? '',
  workouts: (json['workouts'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Workout.fromJson(e as Map<String, dynamic>)),
  ),
  phase3Changes:
      (json['phase3Changes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  running: Running.fromJson(json['running'] as Map<String, dynamic>),
  warmup:
      (json['warmup'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  cooldown:
      (json['cooldown'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  dailyMobility:
      (json['dailyMobility'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  progressionRules:
      (json['progressionRules'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  nutritionTargets: (json['nutritionTargets'] as List<dynamic>)
      .map((e) => NutritionTarget.fromJson(e as Map<String, dynamic>))
      .toList(),
  maintenanceWeeks: MaintenanceWeeks.fromJson(
    json['maintenanceWeeks'] as Map<String, dynamic>,
  ),
  dailyTargets: DailyTargets.fromJson(
    json['dailyTargets'] as Map<String, dynamic>,
  ),
  mealSlots: (json['mealSlots'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, MealSlot.fromJson(e as Map<String, dynamic>)),
  ),
  foods: (json['foods'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Food.fromJson(e as Map<String, dynamic>)),
  ),
  mealPlan: (json['mealPlan'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(
      k,
      (e as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ),
    ),
  ),
  mealPlanTotals: (json['mealPlanTotals'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, Macros.fromJson(e as Map<String, dynamic>)),
  ),
  mealPlanWeek31Add:
      (json['mealPlanWeek31Add'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  supplements: (json['supplements'] as List<dynamic>)
      .map((e) => Supplement.fromJson(e as Map<String, dynamic>))
      .toList(),
  smoking: Smoking.fromJson(json['smoking'] as Map<String, dynamic>),
  tracking: Tracking.fromJson(json['tracking'] as Map<String, dynamic>),
  adjustmentRules:
      (json['adjustmentRules'] as List<dynamic>?)
          ?.map((e) => AdjustmentRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  milestones:
      (json['milestones'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
      const [],
  photoBaseline: json['photoBaseline'] as Map<String, dynamic>? ?? const {},
);

Map<String, dynamic> _$PlanToJson(_Plan instance) => <String, dynamic>{
  'meta': instance.meta,
  'profile': instance.profile,
  'phases': instance.phases,
  'deloadWeeks': instance.deloadWeeks,
  'deloadRule': instance.deloadRule,
  'schedule': instance.schedule,
  'scheduleNote': instance.scheduleNote,
  'workouts': instance.workouts,
  'phase3Changes': instance.phase3Changes,
  'running': instance.running,
  'warmup': instance.warmup,
  'cooldown': instance.cooldown,
  'dailyMobility': instance.dailyMobility,
  'progressionRules': instance.progressionRules,
  'nutritionTargets': instance.nutritionTargets,
  'maintenanceWeeks': instance.maintenanceWeeks,
  'dailyTargets': instance.dailyTargets,
  'mealSlots': instance.mealSlots,
  'foods': instance.foods,
  'mealPlan': instance.mealPlan,
  'mealPlanTotals': instance.mealPlanTotals,
  'mealPlanWeek31Add': instance.mealPlanWeek31Add,
  'supplements': instance.supplements,
  'smoking': instance.smoking,
  'tracking': instance.tracking,
  'adjustmentRules': instance.adjustmentRules,
  'milestones': instance.milestones,
  'photoBaseline': instance.photoBaseline,
};

_Meta _$MetaFromJson(Map<String, dynamic> json) => _Meta(
  version: (json['version'] as num).toInt(),
  startDate: json['startDate'] as String,
);

Map<String, dynamic> _$MetaToJson(_Meta instance) => <String, dynamic>{
  'version': instance.version,
  'startDate': instance.startDate,
};

_Phase _$PhaseFromJson(Map<String, dynamic> json) => _Phase(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  weeks: Range.fromJson(json['weeks'] as Object),
  start: json['start'] as String,
  end: json['end'] as String,
  entryCheck: json['entryCheck'] as String?,
);

Map<String, dynamic> _$PhaseToJson(_Phase instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'weeks': instance.weeks,
  'start': instance.start,
  'end': instance.end,
  'entryCheck': instance.entryCheck,
};

_Workout _$WorkoutFromJson(Map<String, dynamic> json) => _Workout(
  name: json['name'] as String,
  phase: (json['phase'] as num).toInt(),
  rounds: (json['rounds'] as num?)?.toInt(),
  restBetweenRoundsSec: (json['restBetweenRoundsSec'] as num?)?.toInt(),
  exercises: (json['exercises'] as List<dynamic>)
      .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$WorkoutToJson(_Workout instance) => <String, dynamic>{
  'name': instance.name,
  'phase': instance.phase,
  'rounds': instance.rounds,
  'restBetweenRoundsSec': instance.restBetweenRoundsSec,
  'exercises': instance.exercises,
};

_Exercise _$ExerciseFromJson(Map<String, dynamic> json) => _Exercise(
  id: json['id'] as String,
  name: json['name'] as String,
  sets: (json['sets'] as num).toInt(),
  repMin: (json['repMin'] as num?)?.toInt(),
  repMax: (json['repMax'] as num?)?.toInt(),
  unit: json['unit'] as String? ?? 'reps',
  perSide: json['perSide'] as bool? ?? false,
  rpe: json['rpe'] as String?,
  restSec: (json['restSec'] as num?)?.toInt(),
  cue: json['cue'] as String? ?? '',
  substitutes:
      (json['substitutes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ExerciseToJson(_Exercise instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sets': instance.sets,
  'repMin': instance.repMin,
  'repMax': instance.repMax,
  'unit': instance.unit,
  'perSide': instance.perSide,
  'rpe': instance.rpe,
  'restSec': instance.restSec,
  'cue': instance.cue,
  'substitutes': instance.substitutes,
};

_Running _$RunningFromJson(Map<String, dynamic> json) => _Running(
  phase1: (json['phase1'] as List<dynamic>)
      .map((e) => RunBlock.fromJson(e as Map<String, dynamic>))
      .toList(),
  phase2Intervals: (json['phase2_intervals'] as List<dynamic>)
      .map((e) => RunBlock.fromJson(e as Map<String, dynamic>))
      .toList(),
  phase2Long: (json['phase2_long'] as List<dynamic>)
      .map((e) => RunBlock.fromJson(e as Map<String, dynamic>))
      .toList(),
  phase3: Map<String, String>.from(json['phase3'] as Map),
  tests:
      (json['tests'] as List<dynamic>?)
          ?.map((e) => RunTest.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$RunningToJson(_Running instance) => <String, dynamic>{
  'phase1': instance.phase1,
  'phase2_intervals': instance.phase2Intervals,
  'phase2_long': instance.phase2Long,
  'phase3': instance.phase3,
  'tests': instance.tests,
};

_RunBlock _$RunBlockFromJson(Map<String, dynamic> json) => _RunBlock(
  weeks: Range.fromJson(json['weeks'] as Object),
  set: json['set'] as String?,
  totalMin: (json['totalMin'] as num?)?.toInt(),
  min: json['min'] == null ? null : Range.fromJson(json['min'] as Object),
);

Map<String, dynamic> _$RunBlockToJson(_RunBlock instance) => <String, dynamic>{
  'weeks': instance.weeks,
  'set': instance.set,
  'totalMin': instance.totalMin,
  'min': instance.min,
};

_RunTest _$RunTestFromJson(Map<String, dynamic> json) => _RunTest(
  week: (json['week'] as num).toInt(),
  target: json['target'] as String,
);

Map<String, dynamic> _$RunTestToJson(_RunTest instance) => <String, dynamic>{
  'week': instance.week,
  'target': instance.target,
};

_NutritionTarget _$NutritionTargetFromJson(Map<String, dynamic> json) =>
    _NutritionTarget(
      weeks: Range.fromJson(json['weeks'] as Object),
      goal: json['goal'] as String? ?? '',
      kcal: Range.fromJson(json['kcal'] as Object),
      proteinG: Range.fromJson(json['proteinG'] as Object),
      fatG: Range.fromJson(json['fatG'] as Object),
      carbG: Range.fromJson(json['carbG'] as Object),
      fibreG: Range.fromJson(json['fibreG'] as Object),
    );

Map<String, dynamic> _$NutritionTargetToJson(_NutritionTarget instance) =>
    <String, dynamic>{
      'weeks': instance.weeks,
      'goal': instance.goal,
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'fatG': instance.fatG,
      'carbG': instance.carbG,
      'fibreG': instance.fibreG,
    };

_MaintenanceWeeks _$MaintenanceWeeksFromJson(Map<String, dynamic> json) =>
    _MaintenanceWeeks(
      weeks: (json['weeks'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      kcal: (json['kcal'] as num).toInt(),
    );

Map<String, dynamic> _$MaintenanceWeeksToJson(_MaintenanceWeeks instance) =>
    <String, dynamic>{'weeks': instance.weeks, 'kcal': instance.kcal};

_DailyTargets _$DailyTargetsFromJson(Map<String, dynamic> json) =>
    _DailyTargets(
      waterL: (json['waterL'] as num).toDouble(),
      waterExtraPerTrainingHourL:
          (json['waterExtraPerTrainingHourL'] as num?)?.toDouble() ?? 0,
      saltGMax: (json['saltGMax'] as num?)?.toDouble(),
      addedSugarGMax: (json['addedSugarGMax'] as num?)?.toDouble(),
      steps: (json['steps'] as List<dynamic>)
          .map((e) => StepTarget.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DailyTargetsToJson(_DailyTargets instance) =>
    <String, dynamic>{
      'waterL': instance.waterL,
      'waterExtraPerTrainingHourL': instance.waterExtraPerTrainingHourL,
      'saltGMax': instance.saltGMax,
      'addedSugarGMax': instance.addedSugarGMax,
      'steps': instance.steps,
    };

_StepTarget _$StepTargetFromJson(Map<String, dynamic> json) => _StepTarget(
  weeks: Range.fromJson(json['weeks'] as Object),
  steps: (json['steps'] as num).toInt(),
);

Map<String, dynamic> _$StepTargetToJson(_StepTarget instance) =>
    <String, dynamic>{'weeks': instance.weeks, 'steps': instance.steps};

_MealSlot _$MealSlotFromJson(Map<String, dynamic> json) =>
    _MealSlot(time: json['time'] as String);

Map<String, dynamic> _$MealSlotToJson(_MealSlot instance) => <String, dynamic>{
  'time': instance.time,
};

_Food _$FoodFromJson(Map<String, dynamic> json) => _Food(
  name: json['name'] as String,
  kcal: (json['kcal'] as num).toDouble(),
  proteinG: (json['proteinG'] as num).toDouble(),
  carbG: (json['carbG'] as num).toDouble(),
  fatG: (json['fatG'] as num).toDouble(),
  fibreG: (json['fibreG'] as num).toDouble(),
);

Map<String, dynamic> _$FoodToJson(_Food instance) => <String, dynamic>{
  'name': instance.name,
  'kcal': instance.kcal,
  'proteinG': instance.proteinG,
  'carbG': instance.carbG,
  'fatG': instance.fatG,
  'fibreG': instance.fibreG,
};

_Macros _$MacrosFromJson(Map<String, dynamic> json) => _Macros(
  kcal: (json['kcal'] as num).toDouble(),
  proteinG: (json['proteinG'] as num).toDouble(),
  carbG: (json['carbG'] as num).toDouble(),
  fatG: (json['fatG'] as num).toDouble(),
  fibreG: (json['fibreG'] as num).toDouble(),
);

Map<String, dynamic> _$MacrosToJson(_Macros instance) => <String, dynamic>{
  'kcal': instance.kcal,
  'proteinG': instance.proteinG,
  'carbG': instance.carbG,
  'fatG': instance.fatG,
  'fibreG': instance.fibreG,
};

_Supplement _$SupplementFromJson(Map<String, dynamic> json) => _Supplement(
  id: json['id'] as String,
  name: json['name'] as String,
  dose: json['dose'] as String,
  timing: json['timing'] as String?,
  startWeek: (json['startWeek'] as num?)?.toInt(),
  condition: json['condition'] as String?,
  cycle: json['cycle'] as String?,
  stopIf:
      (json['stopIf'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  optional: json['optional'] as bool?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$SupplementToJson(_Supplement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dose': instance.dose,
      'timing': instance.timing,
      'startWeek': instance.startWeek,
      'condition': instance.condition,
      'cycle': instance.cycle,
      'stopIf': instance.stopIf,
      'optional': instance.optional,
      'note': instance.note,
    };

_Smoking _$SmokingFromJson(Map<String, dynamic> json) => _Smoking(
  baselinePerDay: (json['baselinePerDay'] as num).toInt(),
  quitDate: json['quitDate'] as String,
  quitline: json['quitline'] as String,
);

Map<String, dynamic> _$SmokingToJson(_Smoking instance) => <String, dynamic>{
  'baselinePerDay': instance.baselinePerDay,
  'quitDate': instance.quitDate,
  'quitline': instance.quitline,
};

_Tracking _$TrackingFromJson(Map<String, dynamic> json) => _Tracking(
  checkInEveryDays: (json['checkInEveryDays'] as num).toInt(),
  photoAnalysis: PhotoAnalysis.fromJson(
    json['photoAnalysis'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$TrackingToJson(_Tracking instance) => <String, dynamic>{
  'checkInEveryDays': instance.checkInEveryDays,
  'photoAnalysis': instance.photoAnalysis,
};

_PhotoAnalysis _$PhotoAnalysisFromJson(Map<String, dynamic> json) =>
    _PhotoAnalysis(
      next: json['next'] as String,
      storeLine: json['storeLine'] as String? ?? '',
    );

Map<String, dynamic> _$PhotoAnalysisToJson(_PhotoAnalysis instance) =>
    <String, dynamic>{'next': instance.next, 'storeLine': instance.storeLine};

_AdjustmentRule _$AdjustmentRuleFromJson(Map<String, dynamic> json) =>
    _AdjustmentRule(
      phase: json['phase'] as String?,
      condition: json['if'] as String,
      action: json['then'] as String,
    );

Map<String, dynamic> _$AdjustmentRuleToJson(_AdjustmentRule instance) =>
    <String, dynamic>{
      'phase': instance.phase,
      'if': instance.condition,
      'then': instance.action,
    };
