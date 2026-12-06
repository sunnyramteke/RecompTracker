// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Plan {

 Meta get meta; Map<String, dynamic> get profile; List<Phase> get phases; List<int> get deloadWeeks; String get deloadRule; Map<String, Map<String, String>> get schedule; String get scheduleNote; Map<String, Workout> get workouts; List<String> get phase3Changes; Running get running; List<String> get warmup; List<String> get cooldown; List<String> get dailyMobility; List<String> get progressionRules; List<NutritionTarget> get nutritionTargets; MaintenanceWeeks get maintenanceWeeks; DailyTargets get dailyTargets; Map<String, MealSlot> get mealSlots; Map<String, Food> get foods; Map<String, Map<String, List<String>>> get mealPlan; Map<String, Macros> get mealPlanTotals; List<String> get mealPlanWeek31Add; List<Supplement> get supplements; Smoking get smoking; Tracking get tracking; List<AdjustmentRule> get adjustmentRules; List<Map<String, dynamic>> get milestones; Map<String, dynamic> get photoBaseline;
/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanCopyWith<Plan> get copyWith => _$PlanCopyWithImpl<Plan>(this as Plan, _$identity);

  /// Serializes this Plan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Plan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Plan&&(identical(other.meta, _this.meta) || other.meta == _this.meta)&&const DeepCollectionEquality().equals(other.profile, _this.profile)&&const DeepCollectionEquality().equals(other.phases, _this.phases)&&const DeepCollectionEquality().equals(other.deloadWeeks, _this.deloadWeeks)&&(identical(other.deloadRule, _this.deloadRule) || other.deloadRule == _this.deloadRule)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.scheduleNote, _this.scheduleNote) || other.scheduleNote == _this.scheduleNote)&&const DeepCollectionEquality().equals(other.workouts, _this.workouts)&&const DeepCollectionEquality().equals(other.phase3Changes, _this.phase3Changes)&&(identical(other.running, _this.running) || other.running == _this.running)&&const DeepCollectionEquality().equals(other.warmup, _this.warmup)&&const DeepCollectionEquality().equals(other.cooldown, _this.cooldown)&&const DeepCollectionEquality().equals(other.dailyMobility, _this.dailyMobility)&&const DeepCollectionEquality().equals(other.progressionRules, _this.progressionRules)&&const DeepCollectionEquality().equals(other.nutritionTargets, _this.nutritionTargets)&&(identical(other.maintenanceWeeks, _this.maintenanceWeeks) || other.maintenanceWeeks == _this.maintenanceWeeks)&&(identical(other.dailyTargets, _this.dailyTargets) || other.dailyTargets == _this.dailyTargets)&&const DeepCollectionEquality().equals(other.mealSlots, _this.mealSlots)&&const DeepCollectionEquality().equals(other.foods, _this.foods)&&const DeepCollectionEquality().equals(other.mealPlan, _this.mealPlan)&&const DeepCollectionEquality().equals(other.mealPlanTotals, _this.mealPlanTotals)&&const DeepCollectionEquality().equals(other.mealPlanWeek31Add, _this.mealPlanWeek31Add)&&const DeepCollectionEquality().equals(other.supplements, _this.supplements)&&(identical(other.smoking, _this.smoking) || other.smoking == _this.smoking)&&(identical(other.tracking, _this.tracking) || other.tracking == _this.tracking)&&const DeepCollectionEquality().equals(other.adjustmentRules, _this.adjustmentRules)&&const DeepCollectionEquality().equals(other.milestones, _this.milestones)&&const DeepCollectionEquality().equals(other.photoBaseline, _this.photoBaseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Plan;
  return Object.hashAll([runtimeType,_this.meta,const DeepCollectionEquality().hash(_this.profile),const DeepCollectionEquality().hash(_this.phases),const DeepCollectionEquality().hash(_this.deloadWeeks),_this.deloadRule,const DeepCollectionEquality().hash(_this.schedule),_this.scheduleNote,const DeepCollectionEquality().hash(_this.workouts),const DeepCollectionEquality().hash(_this.phase3Changes),_this.running,const DeepCollectionEquality().hash(_this.warmup),const DeepCollectionEquality().hash(_this.cooldown),const DeepCollectionEquality().hash(_this.dailyMobility),const DeepCollectionEquality().hash(_this.progressionRules),const DeepCollectionEquality().hash(_this.nutritionTargets),_this.maintenanceWeeks,_this.dailyTargets,const DeepCollectionEquality().hash(_this.mealSlots),const DeepCollectionEquality().hash(_this.foods),const DeepCollectionEquality().hash(_this.mealPlan),const DeepCollectionEquality().hash(_this.mealPlanTotals),const DeepCollectionEquality().hash(_this.mealPlanWeek31Add),const DeepCollectionEquality().hash(_this.supplements),_this.smoking,_this.tracking,const DeepCollectionEquality().hash(_this.adjustmentRules),const DeepCollectionEquality().hash(_this.milestones),const DeepCollectionEquality().hash(_this.photoBaseline)]);
}

@override
String toString() {
  final _this = this as Plan;
  return 'Plan(meta: ${_this.meta}, profile: ${_this.profile}, phases: ${_this.phases}, deloadWeeks: ${_this.deloadWeeks}, deloadRule: ${_this.deloadRule}, schedule: ${_this.schedule}, scheduleNote: ${_this.scheduleNote}, workouts: ${_this.workouts}, phase3Changes: ${_this.phase3Changes}, running: ${_this.running}, warmup: ${_this.warmup}, cooldown: ${_this.cooldown}, dailyMobility: ${_this.dailyMobility}, progressionRules: ${_this.progressionRules}, nutritionTargets: ${_this.nutritionTargets}, maintenanceWeeks: ${_this.maintenanceWeeks}, dailyTargets: ${_this.dailyTargets}, mealSlots: ${_this.mealSlots}, foods: ${_this.foods}, mealPlan: ${_this.mealPlan}, mealPlanTotals: ${_this.mealPlanTotals}, mealPlanWeek31Add: ${_this.mealPlanWeek31Add}, supplements: ${_this.supplements}, smoking: ${_this.smoking}, tracking: ${_this.tracking}, adjustmentRules: ${_this.adjustmentRules}, milestones: ${_this.milestones}, photoBaseline: ${_this.photoBaseline})';
}


}

/// @nodoc
abstract mixin class $PlanCopyWith<$Res>  {
  factory $PlanCopyWith(Plan value, $Res Function(Plan) _then) = _$PlanCopyWithImpl;
@useResult
$Res call({
 Meta meta, Map<String, dynamic> profile, List<Phase> phases, List<int> deloadWeeks, String deloadRule, Map<String, Map<String, String>> schedule, String scheduleNote, Map<String, Workout> workouts, List<String> phase3Changes, Running running, List<String> warmup, List<String> cooldown, List<String> dailyMobility, List<String> progressionRules, List<NutritionTarget> nutritionTargets, MaintenanceWeeks maintenanceWeeks, DailyTargets dailyTargets, Map<String, MealSlot> mealSlots, Map<String, Food> foods, Map<String, Map<String, List<String>>> mealPlan, Map<String, Macros> mealPlanTotals, List<String> mealPlanWeek31Add, List<Supplement> supplements, Smoking smoking, Tracking tracking, List<AdjustmentRule> adjustmentRules, List<Map<String, dynamic>> milestones, Map<String, dynamic> photoBaseline
});


$MetaCopyWith<$Res> get meta;$RunningCopyWith<$Res> get running;$MaintenanceWeeksCopyWith<$Res> get maintenanceWeeks;$DailyTargetsCopyWith<$Res> get dailyTargets;$SmokingCopyWith<$Res> get smoking;$TrackingCopyWith<$Res> get tracking;

}
/// @nodoc
class _$PlanCopyWithImpl<$Res>
    implements $PlanCopyWith<$Res> {
  _$PlanCopyWithImpl(this._self, this._then);

  final Plan _self;
  final $Res Function(Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meta = null,Object? profile = null,Object? phases = null,Object? deloadWeeks = null,Object? deloadRule = null,Object? schedule = null,Object? scheduleNote = null,Object? workouts = null,Object? phase3Changes = null,Object? running = null,Object? warmup = null,Object? cooldown = null,Object? dailyMobility = null,Object? progressionRules = null,Object? nutritionTargets = null,Object? maintenanceWeeks = null,Object? dailyTargets = null,Object? mealSlots = null,Object? foods = null,Object? mealPlan = null,Object? mealPlanTotals = null,Object? mealPlanWeek31Add = null,Object? supplements = null,Object? smoking = null,Object? tracking = null,Object? adjustmentRules = null,Object? milestones = null,Object? photoBaseline = null,}) {
  return _then(Plan(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,phases: null == phases ? _self.phases : phases // ignore: cast_nullable_to_non_nullable
as List<Phase>,deloadWeeks: null == deloadWeeks ? _self.deloadWeeks : deloadWeeks // ignore: cast_nullable_to_non_nullable
as List<int>,deloadRule: null == deloadRule ? _self.deloadRule : deloadRule // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,scheduleNote: null == scheduleNote ? _self.scheduleNote : scheduleNote // ignore: cast_nullable_to_non_nullable
as String,workouts: null == workouts ? _self.workouts : workouts // ignore: cast_nullable_to_non_nullable
as Map<String, Workout>,phase3Changes: null == phase3Changes ? _self.phase3Changes : phase3Changes // ignore: cast_nullable_to_non_nullable
as List<String>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as Running,warmup: null == warmup ? _self.warmup : warmup // ignore: cast_nullable_to_non_nullable
as List<String>,cooldown: null == cooldown ? _self.cooldown : cooldown // ignore: cast_nullable_to_non_nullable
as List<String>,dailyMobility: null == dailyMobility ? _self.dailyMobility : dailyMobility // ignore: cast_nullable_to_non_nullable
as List<String>,progressionRules: null == progressionRules ? _self.progressionRules : progressionRules // ignore: cast_nullable_to_non_nullable
as List<String>,nutritionTargets: null == nutritionTargets ? _self.nutritionTargets : nutritionTargets // ignore: cast_nullable_to_non_nullable
as List<NutritionTarget>,maintenanceWeeks: null == maintenanceWeeks ? _self.maintenanceWeeks : maintenanceWeeks // ignore: cast_nullable_to_non_nullable
as MaintenanceWeeks,dailyTargets: null == dailyTargets ? _self.dailyTargets : dailyTargets // ignore: cast_nullable_to_non_nullable
as DailyTargets,mealSlots: null == mealSlots ? _self.mealSlots : mealSlots // ignore: cast_nullable_to_non_nullable
as Map<String, MealSlot>,foods: null == foods ? _self.foods : foods // ignore: cast_nullable_to_non_nullable
as Map<String, Food>,mealPlan: null == mealPlan ? _self.mealPlan : mealPlan // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, List<String>>>,mealPlanTotals: null == mealPlanTotals ? _self.mealPlanTotals : mealPlanTotals // ignore: cast_nullable_to_non_nullable
as Map<String, Macros>,mealPlanWeek31Add: null == mealPlanWeek31Add ? _self.mealPlanWeek31Add : mealPlanWeek31Add // ignore: cast_nullable_to_non_nullable
as List<String>,supplements: null == supplements ? _self.supplements : supplements // ignore: cast_nullable_to_non_nullable
as List<Supplement>,smoking: null == smoking ? _self.smoking : smoking // ignore: cast_nullable_to_non_nullable
as Smoking,tracking: null == tracking ? _self.tracking : tracking // ignore: cast_nullable_to_non_nullable
as Tracking,adjustmentRules: null == adjustmentRules ? _self.adjustmentRules : adjustmentRules // ignore: cast_nullable_to_non_nullable
as List<AdjustmentRule>,milestones: null == milestones ? _self.milestones : milestones // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,photoBaseline: null == photoBaseline ? _self.photoBaseline : photoBaseline // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaCopyWith<$Res> get meta {
  
  return $MetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunningCopyWith<$Res> get running {
  
  return $RunningCopyWith<$Res>(_self.running, (value) {
    return _then(_self.copyWith(running: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceWeeksCopyWith<$Res> get maintenanceWeeks {
  
  return $MaintenanceWeeksCopyWith<$Res>(_self.maintenanceWeeks, (value) {
    return _then(_self.copyWith(maintenanceWeeks: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyTargetsCopyWith<$Res> get dailyTargets {
  
  return $DailyTargetsCopyWith<$Res>(_self.dailyTargets, (value) {
    return _then(_self.copyWith(dailyTargets: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SmokingCopyWith<$Res> get smoking {
  
  return $SmokingCopyWith<$Res>(_self.smoking, (value) {
    return _then(_self.copyWith(smoking: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackingCopyWith<$Res> get tracking {
  
  return $TrackingCopyWith<$Res>(_self.tracking, (value) {
    return _then(_self.copyWith(tracking: value));
  });
}
}


/// Adds pattern-matching-related methods to [Plan].
extension PlanPatterns on Plan {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Plan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Plan value)  $default,){
final _that = this;
switch (_that) {
case _Plan():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Plan value)?  $default,){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Meta meta,  Map<String, dynamic> profile,  List<Phase> phases,  List<int> deloadWeeks,  String deloadRule,  Map<String, Map<String, String>> schedule,  String scheduleNote,  Map<String, Workout> workouts,  List<String> phase3Changes,  Running running,  List<String> warmup,  List<String> cooldown,  List<String> dailyMobility,  List<String> progressionRules,  List<NutritionTarget> nutritionTargets,  MaintenanceWeeks maintenanceWeeks,  DailyTargets dailyTargets,  Map<String, MealSlot> mealSlots,  Map<String, Food> foods,  Map<String, Map<String, List<String>>> mealPlan,  Map<String, Macros> mealPlanTotals,  List<String> mealPlanWeek31Add,  List<Supplement> supplements,  Smoking smoking,  Tracking tracking,  List<AdjustmentRule> adjustmentRules,  List<Map<String, dynamic>> milestones,  Map<String, dynamic> photoBaseline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.meta,_that.profile,_that.phases,_that.deloadWeeks,_that.deloadRule,_that.schedule,_that.scheduleNote,_that.workouts,_that.phase3Changes,_that.running,_that.warmup,_that.cooldown,_that.dailyMobility,_that.progressionRules,_that.nutritionTargets,_that.maintenanceWeeks,_that.dailyTargets,_that.mealSlots,_that.foods,_that.mealPlan,_that.mealPlanTotals,_that.mealPlanWeek31Add,_that.supplements,_that.smoking,_that.tracking,_that.adjustmentRules,_that.milestones,_that.photoBaseline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Meta meta,  Map<String, dynamic> profile,  List<Phase> phases,  List<int> deloadWeeks,  String deloadRule,  Map<String, Map<String, String>> schedule,  String scheduleNote,  Map<String, Workout> workouts,  List<String> phase3Changes,  Running running,  List<String> warmup,  List<String> cooldown,  List<String> dailyMobility,  List<String> progressionRules,  List<NutritionTarget> nutritionTargets,  MaintenanceWeeks maintenanceWeeks,  DailyTargets dailyTargets,  Map<String, MealSlot> mealSlots,  Map<String, Food> foods,  Map<String, Map<String, List<String>>> mealPlan,  Map<String, Macros> mealPlanTotals,  List<String> mealPlanWeek31Add,  List<Supplement> supplements,  Smoking smoking,  Tracking tracking,  List<AdjustmentRule> adjustmentRules,  List<Map<String, dynamic>> milestones,  Map<String, dynamic> photoBaseline)  $default,) {final _that = this;
switch (_that) {
case _Plan():
return $default(_that.meta,_that.profile,_that.phases,_that.deloadWeeks,_that.deloadRule,_that.schedule,_that.scheduleNote,_that.workouts,_that.phase3Changes,_that.running,_that.warmup,_that.cooldown,_that.dailyMobility,_that.progressionRules,_that.nutritionTargets,_that.maintenanceWeeks,_that.dailyTargets,_that.mealSlots,_that.foods,_that.mealPlan,_that.mealPlanTotals,_that.mealPlanWeek31Add,_that.supplements,_that.smoking,_that.tracking,_that.adjustmentRules,_that.milestones,_that.photoBaseline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Meta meta,  Map<String, dynamic> profile,  List<Phase> phases,  List<int> deloadWeeks,  String deloadRule,  Map<String, Map<String, String>> schedule,  String scheduleNote,  Map<String, Workout> workouts,  List<String> phase3Changes,  Running running,  List<String> warmup,  List<String> cooldown,  List<String> dailyMobility,  List<String> progressionRules,  List<NutritionTarget> nutritionTargets,  MaintenanceWeeks maintenanceWeeks,  DailyTargets dailyTargets,  Map<String, MealSlot> mealSlots,  Map<String, Food> foods,  Map<String, Map<String, List<String>>> mealPlan,  Map<String, Macros> mealPlanTotals,  List<String> mealPlanWeek31Add,  List<Supplement> supplements,  Smoking smoking,  Tracking tracking,  List<AdjustmentRule> adjustmentRules,  List<Map<String, dynamic>> milestones,  Map<String, dynamic> photoBaseline)?  $default,) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.meta,_that.profile,_that.phases,_that.deloadWeeks,_that.deloadRule,_that.schedule,_that.scheduleNote,_that.workouts,_that.phase3Changes,_that.running,_that.warmup,_that.cooldown,_that.dailyMobility,_that.progressionRules,_that.nutritionTargets,_that.maintenanceWeeks,_that.dailyTargets,_that.mealSlots,_that.foods,_that.mealPlan,_that.mealPlanTotals,_that.mealPlanWeek31Add,_that.supplements,_that.smoking,_that.tracking,_that.adjustmentRules,_that.milestones,_that.photoBaseline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Plan extends Plan {
  const _Plan({required this.meta,  Map<String, dynamic> profile = const {}, required  List<Phase> phases, required  List<int> deloadWeeks, this.deloadRule = '', required  Map<String, Map<String, String>> schedule, this.scheduleNote = '', required  Map<String, Workout> workouts,  List<String> phase3Changes = const [], required this.running,  List<String> warmup = const [],  List<String> cooldown = const [],  List<String> dailyMobility = const [],  List<String> progressionRules = const [], required  List<NutritionTarget> nutritionTargets, required this.maintenanceWeeks, required this.dailyTargets, required  Map<String, MealSlot> mealSlots, required  Map<String, Food> foods, required  Map<String, Map<String, List<String>>> mealPlan, required  Map<String, Macros> mealPlanTotals,  List<String> mealPlanWeek31Add = const [], required  List<Supplement> supplements, required this.smoking, required this.tracking,  List<AdjustmentRule> adjustmentRules = const [],  List<Map<String, dynamic>> milestones = const [],  Map<String, dynamic> photoBaseline = const {}}): _profile = profile,_phases = phases,_deloadWeeks = deloadWeeks,_schedule = schedule,_workouts = workouts,_phase3Changes = phase3Changes,_warmup = warmup,_cooldown = cooldown,_dailyMobility = dailyMobility,_progressionRules = progressionRules,_nutritionTargets = nutritionTargets,_mealSlots = mealSlots,_foods = foods,_mealPlan = mealPlan,_mealPlanTotals = mealPlanTotals,_mealPlanWeek31Add = mealPlanWeek31Add,_supplements = supplements,_adjustmentRules = adjustmentRules,_milestones = milestones,_photoBaseline = photoBaseline,super._();
  factory _Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

@override final  Meta meta;
 final  Map<String, dynamic> _profile;
@override@JsonKey() Map<String, dynamic> get profile {
  if (_profile is EqualUnmodifiableMapView) return _profile;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_profile);
}

 final  List<Phase> _phases;
@override List<Phase> get phases {
  if (_phases is EqualUnmodifiableListView) return _phases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phases);
}

 final  List<int> _deloadWeeks;
@override List<int> get deloadWeeks {
  if (_deloadWeeks is EqualUnmodifiableListView) return _deloadWeeks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deloadWeeks);
}

@override@JsonKey() final  String deloadRule;
 final  Map<String, Map<String, String>> _schedule;
@override Map<String, Map<String, String>> get schedule {
  if (_schedule is EqualUnmodifiableMapView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_schedule);
}

@override@JsonKey() final  String scheduleNote;
 final  Map<String, Workout> _workouts;
@override Map<String, Workout> get workouts {
  if (_workouts is EqualUnmodifiableMapView) return _workouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_workouts);
}

 final  List<String> _phase3Changes;
@override@JsonKey() List<String> get phase3Changes {
  if (_phase3Changes is EqualUnmodifiableListView) return _phase3Changes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phase3Changes);
}

@override final  Running running;
 final  List<String> _warmup;
@override@JsonKey() List<String> get warmup {
  if (_warmup is EqualUnmodifiableListView) return _warmup;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warmup);
}

 final  List<String> _cooldown;
@override@JsonKey() List<String> get cooldown {
  if (_cooldown is EqualUnmodifiableListView) return _cooldown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cooldown);
}

 final  List<String> _dailyMobility;
@override@JsonKey() List<String> get dailyMobility {
  if (_dailyMobility is EqualUnmodifiableListView) return _dailyMobility;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyMobility);
}

 final  List<String> _progressionRules;
@override@JsonKey() List<String> get progressionRules {
  if (_progressionRules is EqualUnmodifiableListView) return _progressionRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_progressionRules);
}

 final  List<NutritionTarget> _nutritionTargets;
@override List<NutritionTarget> get nutritionTargets {
  if (_nutritionTargets is EqualUnmodifiableListView) return _nutritionTargets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nutritionTargets);
}

@override final  MaintenanceWeeks maintenanceWeeks;
@override final  DailyTargets dailyTargets;
 final  Map<String, MealSlot> _mealSlots;
@override Map<String, MealSlot> get mealSlots {
  if (_mealSlots is EqualUnmodifiableMapView) return _mealSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_mealSlots);
}

 final  Map<String, Food> _foods;
@override Map<String, Food> get foods {
  if (_foods is EqualUnmodifiableMapView) return _foods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_foods);
}

 final  Map<String, Map<String, List<String>>> _mealPlan;
@override Map<String, Map<String, List<String>>> get mealPlan {
  if (_mealPlan is EqualUnmodifiableMapView) return _mealPlan;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_mealPlan);
}

 final  Map<String, Macros> _mealPlanTotals;
@override Map<String, Macros> get mealPlanTotals {
  if (_mealPlanTotals is EqualUnmodifiableMapView) return _mealPlanTotals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_mealPlanTotals);
}

 final  List<String> _mealPlanWeek31Add;
@override@JsonKey() List<String> get mealPlanWeek31Add {
  if (_mealPlanWeek31Add is EqualUnmodifiableListView) return _mealPlanWeek31Add;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mealPlanWeek31Add);
}

 final  List<Supplement> _supplements;
@override List<Supplement> get supplements {
  if (_supplements is EqualUnmodifiableListView) return _supplements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supplements);
}

@override final  Smoking smoking;
@override final  Tracking tracking;
 final  List<AdjustmentRule> _adjustmentRules;
@override@JsonKey() List<AdjustmentRule> get adjustmentRules {
  if (_adjustmentRules is EqualUnmodifiableListView) return _adjustmentRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_adjustmentRules);
}

 final  List<Map<String, dynamic>> _milestones;
@override@JsonKey() List<Map<String, dynamic>> get milestones {
  if (_milestones is EqualUnmodifiableListView) return _milestones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_milestones);
}

 final  Map<String, dynamic> _photoBaseline;
@override@JsonKey() Map<String, dynamic> get photoBaseline {
  if (_photoBaseline is EqualUnmodifiableMapView) return _photoBaseline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_photoBaseline);
}


/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanCopyWith<_Plan> get copyWith => __$PlanCopyWithImpl<_Plan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Plan&&(identical(other.meta, meta) || other.meta == meta)&&const DeepCollectionEquality().equals(other.profile, _profile)&&const DeepCollectionEquality().equals(other.phases, _phases)&&const DeepCollectionEquality().equals(other.deloadWeeks, _deloadWeeks)&&(identical(other.deloadRule, deloadRule) || other.deloadRule == deloadRule)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.scheduleNote, scheduleNote) || other.scheduleNote == scheduleNote)&&const DeepCollectionEquality().equals(other.workouts, _workouts)&&const DeepCollectionEquality().equals(other.phase3Changes, _phase3Changes)&&(identical(other.running, running) || other.running == running)&&const DeepCollectionEquality().equals(other.warmup, _warmup)&&const DeepCollectionEquality().equals(other.cooldown, _cooldown)&&const DeepCollectionEquality().equals(other.dailyMobility, _dailyMobility)&&const DeepCollectionEquality().equals(other.progressionRules, _progressionRules)&&const DeepCollectionEquality().equals(other.nutritionTargets, _nutritionTargets)&&(identical(other.maintenanceWeeks, maintenanceWeeks) || other.maintenanceWeeks == maintenanceWeeks)&&(identical(other.dailyTargets, dailyTargets) || other.dailyTargets == dailyTargets)&&const DeepCollectionEquality().equals(other.mealSlots, _mealSlots)&&const DeepCollectionEquality().equals(other.foods, _foods)&&const DeepCollectionEquality().equals(other.mealPlan, _mealPlan)&&const DeepCollectionEquality().equals(other.mealPlanTotals, _mealPlanTotals)&&const DeepCollectionEquality().equals(other.mealPlanWeek31Add, _mealPlanWeek31Add)&&const DeepCollectionEquality().equals(other.supplements, _supplements)&&(identical(other.smoking, smoking) || other.smoking == smoking)&&(identical(other.tracking, tracking) || other.tracking == tracking)&&const DeepCollectionEquality().equals(other.adjustmentRules, _adjustmentRules)&&const DeepCollectionEquality().equals(other.milestones, _milestones)&&const DeepCollectionEquality().equals(other.photoBaseline, _photoBaseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,meta,const DeepCollectionEquality().hash(_profile),const DeepCollectionEquality().hash(_phases),const DeepCollectionEquality().hash(_deloadWeeks),deloadRule,const DeepCollectionEquality().hash(_schedule),scheduleNote,const DeepCollectionEquality().hash(_workouts),const DeepCollectionEquality().hash(_phase3Changes),running,const DeepCollectionEquality().hash(_warmup),const DeepCollectionEquality().hash(_cooldown),const DeepCollectionEquality().hash(_dailyMobility),const DeepCollectionEquality().hash(_progressionRules),const DeepCollectionEquality().hash(_nutritionTargets),maintenanceWeeks,dailyTargets,const DeepCollectionEquality().hash(_mealSlots),const DeepCollectionEquality().hash(_foods),const DeepCollectionEquality().hash(_mealPlan),const DeepCollectionEquality().hash(_mealPlanTotals),const DeepCollectionEquality().hash(_mealPlanWeek31Add),const DeepCollectionEquality().hash(_supplements),smoking,tracking,const DeepCollectionEquality().hash(_adjustmentRules),const DeepCollectionEquality().hash(_milestones),const DeepCollectionEquality().hash(_photoBaseline)]);
}

@override
String toString() {
    return 'Plan(meta: $meta, profile: $profile, phases: $phases, deloadWeeks: $deloadWeeks, deloadRule: $deloadRule, schedule: $schedule, scheduleNote: $scheduleNote, workouts: $workouts, phase3Changes: $phase3Changes, running: $running, warmup: $warmup, cooldown: $cooldown, dailyMobility: $dailyMobility, progressionRules: $progressionRules, nutritionTargets: $nutritionTargets, maintenanceWeeks: $maintenanceWeeks, dailyTargets: $dailyTargets, mealSlots: $mealSlots, foods: $foods, mealPlan: $mealPlan, mealPlanTotals: $mealPlanTotals, mealPlanWeek31Add: $mealPlanWeek31Add, supplements: $supplements, smoking: $smoking, tracking: $tracking, adjustmentRules: $adjustmentRules, milestones: $milestones, photoBaseline: $photoBaseline)';
}


}

/// @nodoc
abstract mixin class _$PlanCopyWith<$Res> implements $PlanCopyWith<$Res> {
  factory _$PlanCopyWith(_Plan value, $Res Function(_Plan) _then) = __$PlanCopyWithImpl;
@override @useResult
$Res call({
 Meta meta, Map<String, dynamic> profile, List<Phase> phases, List<int> deloadWeeks, String deloadRule, Map<String, Map<String, String>> schedule, String scheduleNote, Map<String, Workout> workouts, List<String> phase3Changes, Running running, List<String> warmup, List<String> cooldown, List<String> dailyMobility, List<String> progressionRules, List<NutritionTarget> nutritionTargets, MaintenanceWeeks maintenanceWeeks, DailyTargets dailyTargets, Map<String, MealSlot> mealSlots, Map<String, Food> foods, Map<String, Map<String, List<String>>> mealPlan, Map<String, Macros> mealPlanTotals, List<String> mealPlanWeek31Add, List<Supplement> supplements, Smoking smoking, Tracking tracking, List<AdjustmentRule> adjustmentRules, List<Map<String, dynamic>> milestones, Map<String, dynamic> photoBaseline
});


@override $MetaCopyWith<$Res> get meta;@override $RunningCopyWith<$Res> get running;@override $MaintenanceWeeksCopyWith<$Res> get maintenanceWeeks;@override $DailyTargetsCopyWith<$Res> get dailyTargets;@override $SmokingCopyWith<$Res> get smoking;@override $TrackingCopyWith<$Res> get tracking;

}
/// @nodoc
class __$PlanCopyWithImpl<$Res>
    implements _$PlanCopyWith<$Res> {
  __$PlanCopyWithImpl(this._self, this._then);

  final _Plan _self;
  final $Res Function(_Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? profile = null,Object? phases = null,Object? deloadWeeks = null,Object? deloadRule = null,Object? schedule = null,Object? scheduleNote = null,Object? workouts = null,Object? phase3Changes = null,Object? running = null,Object? warmup = null,Object? cooldown = null,Object? dailyMobility = null,Object? progressionRules = null,Object? nutritionTargets = null,Object? maintenanceWeeks = null,Object? dailyTargets = null,Object? mealSlots = null,Object? foods = null,Object? mealPlan = null,Object? mealPlanTotals = null,Object? mealPlanWeek31Add = null,Object? supplements = null,Object? smoking = null,Object? tracking = null,Object? adjustmentRules = null,Object? milestones = null,Object? photoBaseline = null,}) {
  return _then(_Plan(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,profile: null == profile ? _self._profile : profile // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,phases: null == phases ? _self._phases : phases // ignore: cast_nullable_to_non_nullable
as List<Phase>,deloadWeeks: null == deloadWeeks ? _self._deloadWeeks : deloadWeeks // ignore: cast_nullable_to_non_nullable
as List<int>,deloadRule: null == deloadRule ? _self.deloadRule : deloadRule // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,scheduleNote: null == scheduleNote ? _self.scheduleNote : scheduleNote // ignore: cast_nullable_to_non_nullable
as String,workouts: null == workouts ? _self._workouts : workouts // ignore: cast_nullable_to_non_nullable
as Map<String, Workout>,phase3Changes: null == phase3Changes ? _self._phase3Changes : phase3Changes // ignore: cast_nullable_to_non_nullable
as List<String>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as Running,warmup: null == warmup ? _self._warmup : warmup // ignore: cast_nullable_to_non_nullable
as List<String>,cooldown: null == cooldown ? _self._cooldown : cooldown // ignore: cast_nullable_to_non_nullable
as List<String>,dailyMobility: null == dailyMobility ? _self._dailyMobility : dailyMobility // ignore: cast_nullable_to_non_nullable
as List<String>,progressionRules: null == progressionRules ? _self._progressionRules : progressionRules // ignore: cast_nullable_to_non_nullable
as List<String>,nutritionTargets: null == nutritionTargets ? _self._nutritionTargets : nutritionTargets // ignore: cast_nullable_to_non_nullable
as List<NutritionTarget>,maintenanceWeeks: null == maintenanceWeeks ? _self.maintenanceWeeks : maintenanceWeeks // ignore: cast_nullable_to_non_nullable
as MaintenanceWeeks,dailyTargets: null == dailyTargets ? _self.dailyTargets : dailyTargets // ignore: cast_nullable_to_non_nullable
as DailyTargets,mealSlots: null == mealSlots ? _self._mealSlots : mealSlots // ignore: cast_nullable_to_non_nullable
as Map<String, MealSlot>,foods: null == foods ? _self._foods : foods // ignore: cast_nullable_to_non_nullable
as Map<String, Food>,mealPlan: null == mealPlan ? _self._mealPlan : mealPlan // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, List<String>>>,mealPlanTotals: null == mealPlanTotals ? _self._mealPlanTotals : mealPlanTotals // ignore: cast_nullable_to_non_nullable
as Map<String, Macros>,mealPlanWeek31Add: null == mealPlanWeek31Add ? _self._mealPlanWeek31Add : mealPlanWeek31Add // ignore: cast_nullable_to_non_nullable
as List<String>,supplements: null == supplements ? _self._supplements : supplements // ignore: cast_nullable_to_non_nullable
as List<Supplement>,smoking: null == smoking ? _self.smoking : smoking // ignore: cast_nullable_to_non_nullable
as Smoking,tracking: null == tracking ? _self.tracking : tracking // ignore: cast_nullable_to_non_nullable
as Tracking,adjustmentRules: null == adjustmentRules ? _self._adjustmentRules : adjustmentRules // ignore: cast_nullable_to_non_nullable
as List<AdjustmentRule>,milestones: null == milestones ? _self._milestones : milestones // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,photoBaseline: null == photoBaseline ? _self._photoBaseline : photoBaseline // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaCopyWith<$Res> get meta {
  
  return $MetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunningCopyWith<$Res> get running {
  
  return $RunningCopyWith<$Res>(_self.running, (value) {
    return _then(_self.copyWith(running: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceWeeksCopyWith<$Res> get maintenanceWeeks {
  
  return $MaintenanceWeeksCopyWith<$Res>(_self.maintenanceWeeks, (value) {
    return _then(_self.copyWith(maintenanceWeeks: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyTargetsCopyWith<$Res> get dailyTargets {
  
  return $DailyTargetsCopyWith<$Res>(_self.dailyTargets, (value) {
    return _then(_self.copyWith(dailyTargets: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SmokingCopyWith<$Res> get smoking {
  
  return $SmokingCopyWith<$Res>(_self.smoking, (value) {
    return _then(_self.copyWith(smoking: value));
  });
}/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackingCopyWith<$Res> get tracking {
  
  return $TrackingCopyWith<$Res>(_self.tracking, (value) {
    return _then(_self.copyWith(tracking: value));
  });
}
}


/// @nodoc
mixin _$Meta {

 int get version; String get startDate;
/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetaCopyWith<Meta> get copyWith => _$MetaCopyWithImpl<Meta>(this as Meta, _$identity);

  /// Serializes this Meta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Meta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Meta&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Meta;
  return Object.hash(runtimeType,_this.version,_this.startDate);
}

@override
String toString() {
  final _this = this as Meta;
  return 'Meta(version: ${_this.version}, startDate: ${_this.startDate})';
}


}

/// @nodoc
abstract mixin class $MetaCopyWith<$Res>  {
  factory $MetaCopyWith(Meta value, $Res Function(Meta) _then) = _$MetaCopyWithImpl;
@useResult
$Res call({
 int version, String startDate
});




}
/// @nodoc
class _$MetaCopyWithImpl<$Res>
    implements $MetaCopyWith<$Res> {
  _$MetaCopyWithImpl(this._self, this._then);

  final Meta _self;
  final $Res Function(Meta) _then;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? startDate = null,}) {
  return _then(Meta(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Meta].
extension MetaPatterns on Meta {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Meta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Meta value)  $default,){
final _that = this;
switch (_that) {
case _Meta():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Meta value)?  $default,){
final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  String startDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that.version,_that.startDate);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  String startDate)  $default,) {final _that = this;
switch (_that) {
case _Meta():
return $default(_that.version,_that.startDate);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  String startDate)?  $default,) {final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that.version,_that.startDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Meta implements Meta {
  const _Meta({required this.version, required this.startDate});
  factory _Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);

@override final  int version;
@override final  String startDate;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetaCopyWith<_Meta> get copyWith => __$MetaCopyWithImpl<_Meta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Meta&&(identical(other.version, version) || other.version == version)&&(identical(other.startDate, startDate) || other.startDate == startDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,startDate);
}

@override
String toString() {
    return 'Meta(version: $version, startDate: $startDate)';
}


}

/// @nodoc
abstract mixin class _$MetaCopyWith<$Res> implements $MetaCopyWith<$Res> {
  factory _$MetaCopyWith(_Meta value, $Res Function(_Meta) _then) = __$MetaCopyWithImpl;
@override @useResult
$Res call({
 int version, String startDate
});




}
/// @nodoc
class __$MetaCopyWithImpl<$Res>
    implements _$MetaCopyWith<$Res> {
  __$MetaCopyWithImpl(this._self, this._then);

  final _Meta _self;
  final $Res Function(_Meta) _then;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? startDate = null,}) {
  return _then(_Meta(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Phase {

 int get id; String get name; Range get weeks; String get start; String get end; String? get entryCheck;
/// Create a copy of Phase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhaseCopyWith<Phase> get copyWith => _$PhaseCopyWithImpl<Phase>(this as Phase, _$identity);

  /// Serializes this Phase to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Phase;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Phase&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.entryCheck, _this.entryCheck) || other.entryCheck == _this.entryCheck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Phase;
  return Object.hash(runtimeType,_this.id,_this.name,_this.weeks,_this.start,_this.end,_this.entryCheck);
}

@override
String toString() {
  final _this = this as Phase;
  return 'Phase(id: ${_this.id}, name: ${_this.name}, weeks: ${_this.weeks}, start: ${_this.start}, end: ${_this.end}, entryCheck: ${_this.entryCheck})';
}


}

/// @nodoc
abstract mixin class $PhaseCopyWith<$Res>  {
  factory $PhaseCopyWith(Phase value, $Res Function(Phase) _then) = _$PhaseCopyWithImpl;
@useResult
$Res call({
 int id, String name, Range weeks, String start, String end, String? entryCheck
});




}
/// @nodoc
class _$PhaseCopyWithImpl<$Res>
    implements $PhaseCopyWith<$Res> {
  _$PhaseCopyWithImpl(this._self, this._then);

  final Phase _self;
  final $Res Function(Phase) _then;

/// Create a copy of Phase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? weeks = null,Object? start = null,Object? end = null,Object? entryCheck = freezed,}) {
  return _then(Phase(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,entryCheck: freezed == entryCheck ? _self.entryCheck : entryCheck // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Phase].
extension PhasePatterns on Phase {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Phase value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Phase() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Phase value)  $default,){
final _that = this;
switch (_that) {
case _Phase():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Phase value)?  $default,){
final _that = this;
switch (_that) {
case _Phase() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  Range weeks,  String start,  String end,  String? entryCheck)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Phase() when $default != null:
return $default(_that.id,_that.name,_that.weeks,_that.start,_that.end,_that.entryCheck);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  Range weeks,  String start,  String end,  String? entryCheck)  $default,) {final _that = this;
switch (_that) {
case _Phase():
return $default(_that.id,_that.name,_that.weeks,_that.start,_that.end,_that.entryCheck);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  Range weeks,  String start,  String end,  String? entryCheck)?  $default,) {final _that = this;
switch (_that) {
case _Phase() when $default != null:
return $default(_that.id,_that.name,_that.weeks,_that.start,_that.end,_that.entryCheck);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Phase implements Phase {
  const _Phase({required this.id, required this.name, required this.weeks, required this.start, required this.end, this.entryCheck});
  factory _Phase.fromJson(Map<String, dynamic> json) => _$PhaseFromJson(json);

@override final  int id;
@override final  String name;
@override final  Range weeks;
@override final  String start;
@override final  String end;
@override final  String? entryCheck;

/// Create a copy of Phase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhaseCopyWith<_Phase> get copyWith => __$PhaseCopyWithImpl<_Phase>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhaseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Phase&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.entryCheck, entryCheck) || other.entryCheck == entryCheck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,weeks,start,end,entryCheck);
}

@override
String toString() {
    return 'Phase(id: $id, name: $name, weeks: $weeks, start: $start, end: $end, entryCheck: $entryCheck)';
}


}

/// @nodoc
abstract mixin class _$PhaseCopyWith<$Res> implements $PhaseCopyWith<$Res> {
  factory _$PhaseCopyWith(_Phase value, $Res Function(_Phase) _then) = __$PhaseCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, Range weeks, String start, String end, String? entryCheck
});




}
/// @nodoc
class __$PhaseCopyWithImpl<$Res>
    implements _$PhaseCopyWith<$Res> {
  __$PhaseCopyWithImpl(this._self, this._then);

  final _Phase _self;
  final $Res Function(_Phase) _then;

/// Create a copy of Phase
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? weeks = null,Object? start = null,Object? end = null,Object? entryCheck = freezed,}) {
  return _then(_Phase(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,entryCheck: freezed == entryCheck ? _self.entryCheck : entryCheck // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Workout {

 String get name; int get phase; int? get rounds; int? get restBetweenRoundsSec; List<Exercise> get exercises;
/// Create a copy of Workout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutCopyWith<Workout> get copyWith => _$WorkoutCopyWithImpl<Workout>(this as Workout, _$identity);

  /// Serializes this Workout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Workout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Workout&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds)&&(identical(other.restBetweenRoundsSec, _this.restBetweenRoundsSec) || other.restBetweenRoundsSec == _this.restBetweenRoundsSec)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Workout;
  return Object.hash(runtimeType,_this.name,_this.phase,_this.rounds,_this.restBetweenRoundsSec,const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as Workout;
  return 'Workout(name: ${_this.name}, phase: ${_this.phase}, rounds: ${_this.rounds}, restBetweenRoundsSec: ${_this.restBetweenRoundsSec}, exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $WorkoutCopyWith<$Res>  {
  factory $WorkoutCopyWith(Workout value, $Res Function(Workout) _then) = _$WorkoutCopyWithImpl;
@useResult
$Res call({
 String name, int phase, int? rounds, int? restBetweenRoundsSec, List<Exercise> exercises
});




}
/// @nodoc
class _$WorkoutCopyWithImpl<$Res>
    implements $WorkoutCopyWith<$Res> {
  _$WorkoutCopyWithImpl(this._self, this._then);

  final Workout _self;
  final $Res Function(Workout) _then;

/// Create a copy of Workout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phase = null,Object? rounds = freezed,Object? restBetweenRoundsSec = freezed,Object? exercises = null,}) {
  return _then(Workout(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as int,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,restBetweenRoundsSec: freezed == restBetweenRoundsSec ? _self.restBetweenRoundsSec : restBetweenRoundsSec // ignore: cast_nullable_to_non_nullable
as int?,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<Exercise>,
  ));
}

}


/// Adds pattern-matching-related methods to [Workout].
extension WorkoutPatterns on Workout {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Workout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Workout() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Workout value)  $default,){
final _that = this;
switch (_that) {
case _Workout():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Workout value)?  $default,){
final _that = this;
switch (_that) {
case _Workout() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int phase,  int? rounds,  int? restBetweenRoundsSec,  List<Exercise> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Workout() when $default != null:
return $default(_that.name,_that.phase,_that.rounds,_that.restBetweenRoundsSec,_that.exercises);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int phase,  int? rounds,  int? restBetweenRoundsSec,  List<Exercise> exercises)  $default,) {final _that = this;
switch (_that) {
case _Workout():
return $default(_that.name,_that.phase,_that.rounds,_that.restBetweenRoundsSec,_that.exercises);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int phase,  int? rounds,  int? restBetweenRoundsSec,  List<Exercise> exercises)?  $default,) {final _that = this;
switch (_that) {
case _Workout() when $default != null:
return $default(_that.name,_that.phase,_that.rounds,_that.restBetweenRoundsSec,_that.exercises);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Workout implements Workout {
  const _Workout({required this.name, required this.phase, this.rounds, this.restBetweenRoundsSec, required  List<Exercise> exercises}): _exercises = exercises;
  factory _Workout.fromJson(Map<String, dynamic> json) => _$WorkoutFromJson(json);

@override final  String name;
@override final  int phase;
@override final  int? rounds;
@override final  int? restBetweenRoundsSec;
 final  List<Exercise> _exercises;
@override List<Exercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}


/// Create a copy of Workout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutCopyWith<_Workout> get copyWith => __$WorkoutCopyWithImpl<_Workout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Workout&&(identical(other.name, name) || other.name == name)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.restBetweenRoundsSec, restBetweenRoundsSec) || other.restBetweenRoundsSec == restBetweenRoundsSec)&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phase,rounds,restBetweenRoundsSec,const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'Workout(name: $name, phase: $phase, rounds: $rounds, restBetweenRoundsSec: $restBetweenRoundsSec, exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$WorkoutCopyWith<$Res> implements $WorkoutCopyWith<$Res> {
  factory _$WorkoutCopyWith(_Workout value, $Res Function(_Workout) _then) = __$WorkoutCopyWithImpl;
@override @useResult
$Res call({
 String name, int phase, int? rounds, int? restBetweenRoundsSec, List<Exercise> exercises
});




}
/// @nodoc
class __$WorkoutCopyWithImpl<$Res>
    implements _$WorkoutCopyWith<$Res> {
  __$WorkoutCopyWithImpl(this._self, this._then);

  final _Workout _self;
  final $Res Function(_Workout) _then;

/// Create a copy of Workout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phase = null,Object? rounds = freezed,Object? restBetweenRoundsSec = freezed,Object? exercises = null,}) {
  return _then(_Workout(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as int,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,restBetweenRoundsSec: freezed == restBetweenRoundsSec ? _self.restBetweenRoundsSec : restBetweenRoundsSec // ignore: cast_nullable_to_non_nullable
as int?,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<Exercise>,
  ));
}


}


/// @nodoc
mixin _$Exercise {

 String get id; String get name; int get sets; int? get repMin; int? get repMax; String get unit; bool get perSide; String? get rpe; int? get restSec; String get cue; List<String> get substitutes;
/// Create a copy of Exercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseCopyWith<Exercise> get copyWith => _$ExerciseCopyWithImpl<Exercise>(this as Exercise, _$identity);

  /// Serializes this Exercise to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Exercise;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Exercise&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sets, _this.sets) || other.sets == _this.sets)&&(identical(other.repMin, _this.repMin) || other.repMin == _this.repMin)&&(identical(other.repMax, _this.repMax) || other.repMax == _this.repMax)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.perSide, _this.perSide) || other.perSide == _this.perSide)&&(identical(other.rpe, _this.rpe) || other.rpe == _this.rpe)&&(identical(other.restSec, _this.restSec) || other.restSec == _this.restSec)&&(identical(other.cue, _this.cue) || other.cue == _this.cue)&&const DeepCollectionEquality().equals(other.substitutes, _this.substitutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Exercise;
  return Object.hash(runtimeType,_this.id,_this.name,_this.sets,_this.repMin,_this.repMax,_this.unit,_this.perSide,_this.rpe,_this.restSec,_this.cue,const DeepCollectionEquality().hash(_this.substitutes));
}

@override
String toString() {
  final _this = this as Exercise;
  return 'Exercise(id: ${_this.id}, name: ${_this.name}, sets: ${_this.sets}, repMin: ${_this.repMin}, repMax: ${_this.repMax}, unit: ${_this.unit}, perSide: ${_this.perSide}, rpe: ${_this.rpe}, restSec: ${_this.restSec}, cue: ${_this.cue}, substitutes: ${_this.substitutes})';
}


}

/// @nodoc
abstract mixin class $ExerciseCopyWith<$Res>  {
  factory $ExerciseCopyWith(Exercise value, $Res Function(Exercise) _then) = _$ExerciseCopyWithImpl;
@useResult
$Res call({
 String id, String name, int sets, int? repMin, int? repMax, String unit, bool perSide, String? rpe, int? restSec, String cue, List<String> substitutes
});




}
/// @nodoc
class _$ExerciseCopyWithImpl<$Res>
    implements $ExerciseCopyWith<$Res> {
  _$ExerciseCopyWithImpl(this._self, this._then);

  final Exercise _self;
  final $Res Function(Exercise) _then;

/// Create a copy of Exercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? sets = null,Object? repMin = freezed,Object? repMax = freezed,Object? unit = null,Object? perSide = null,Object? rpe = freezed,Object? restSec = freezed,Object? cue = null,Object? substitutes = null,}) {
  return _then(Exercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repMin: freezed == repMin ? _self.repMin : repMin // ignore: cast_nullable_to_non_nullable
as int?,repMax: freezed == repMax ? _self.repMax : repMax // ignore: cast_nullable_to_non_nullable
as int?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,perSide: null == perSide ? _self.perSide : perSide // ignore: cast_nullable_to_non_nullable
as bool,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as String?,restSec: freezed == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int?,cue: null == cue ? _self.cue : cue // ignore: cast_nullable_to_non_nullable
as String,substitutes: null == substitutes ? _self.substitutes : substitutes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Exercise].
extension ExercisePatterns on Exercise {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Exercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Exercise() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Exercise value)  $default,){
final _that = this;
switch (_that) {
case _Exercise():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Exercise value)?  $default,){
final _that = this;
switch (_that) {
case _Exercise() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int sets,  int? repMin,  int? repMax,  String unit,  bool perSide,  String? rpe,  int? restSec,  String cue,  List<String> substitutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Exercise() when $default != null:
return $default(_that.id,_that.name,_that.sets,_that.repMin,_that.repMax,_that.unit,_that.perSide,_that.rpe,_that.restSec,_that.cue,_that.substitutes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int sets,  int? repMin,  int? repMax,  String unit,  bool perSide,  String? rpe,  int? restSec,  String cue,  List<String> substitutes)  $default,) {final _that = this;
switch (_that) {
case _Exercise():
return $default(_that.id,_that.name,_that.sets,_that.repMin,_that.repMax,_that.unit,_that.perSide,_that.rpe,_that.restSec,_that.cue,_that.substitutes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int sets,  int? repMin,  int? repMax,  String unit,  bool perSide,  String? rpe,  int? restSec,  String cue,  List<String> substitutes)?  $default,) {final _that = this;
switch (_that) {
case _Exercise() when $default != null:
return $default(_that.id,_that.name,_that.sets,_that.repMin,_that.repMax,_that.unit,_that.perSide,_that.rpe,_that.restSec,_that.cue,_that.substitutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Exercise extends Exercise {
  const _Exercise({required this.id, required this.name, required this.sets, this.repMin, this.repMax, this.unit = 'reps', this.perSide = false, this.rpe, this.restSec, this.cue = '',  List<String> substitutes = const []}): _substitutes = substitutes,super._();
  factory _Exercise.fromJson(Map<String, dynamic> json) => _$ExerciseFromJson(json);

@override final  String id;
@override final  String name;
@override final  int sets;
@override final  int? repMin;
@override final  int? repMax;
@override@JsonKey() final  String unit;
@override@JsonKey() final  bool perSide;
@override final  String? rpe;
@override final  int? restSec;
@override@JsonKey() final  String cue;
 final  List<String> _substitutes;
@override@JsonKey() List<String> get substitutes {
  if (_substitutes is EqualUnmodifiableListView) return _substitutes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_substitutes);
}


/// Create a copy of Exercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseCopyWith<_Exercise> get copyWith => __$ExerciseCopyWithImpl<_Exercise>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Exercise&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repMin, repMin) || other.repMin == repMin)&&(identical(other.repMax, repMax) || other.repMax == repMax)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.perSide, perSide) || other.perSide == perSide)&&(identical(other.rpe, rpe) || other.rpe == rpe)&&(identical(other.restSec, restSec) || other.restSec == restSec)&&(identical(other.cue, cue) || other.cue == cue)&&const DeepCollectionEquality().equals(other.substitutes, _substitutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,sets,repMin,repMax,unit,perSide,rpe,restSec,cue,const DeepCollectionEquality().hash(_substitutes));
}

@override
String toString() {
    return 'Exercise(id: $id, name: $name, sets: $sets, repMin: $repMin, repMax: $repMax, unit: $unit, perSide: $perSide, rpe: $rpe, restSec: $restSec, cue: $cue, substitutes: $substitutes)';
}


}

/// @nodoc
abstract mixin class _$ExerciseCopyWith<$Res> implements $ExerciseCopyWith<$Res> {
  factory _$ExerciseCopyWith(_Exercise value, $Res Function(_Exercise) _then) = __$ExerciseCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int sets, int? repMin, int? repMax, String unit, bool perSide, String? rpe, int? restSec, String cue, List<String> substitutes
});




}
/// @nodoc
class __$ExerciseCopyWithImpl<$Res>
    implements _$ExerciseCopyWith<$Res> {
  __$ExerciseCopyWithImpl(this._self, this._then);

  final _Exercise _self;
  final $Res Function(_Exercise) _then;

/// Create a copy of Exercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? sets = null,Object? repMin = freezed,Object? repMax = freezed,Object? unit = null,Object? perSide = null,Object? rpe = freezed,Object? restSec = freezed,Object? cue = null,Object? substitutes = null,}) {
  return _then(_Exercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repMin: freezed == repMin ? _self.repMin : repMin // ignore: cast_nullable_to_non_nullable
as int?,repMax: freezed == repMax ? _self.repMax : repMax // ignore: cast_nullable_to_non_nullable
as int?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,perSide: null == perSide ? _self.perSide : perSide // ignore: cast_nullable_to_non_nullable
as bool,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as String?,restSec: freezed == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int?,cue: null == cue ? _self.cue : cue // ignore: cast_nullable_to_non_nullable
as String,substitutes: null == substitutes ? _self._substitutes : substitutes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Running {

 List<RunBlock> get phase1;@JsonKey(name: 'phase2_intervals') List<RunBlock> get phase2Intervals;@JsonKey(name: 'phase2_long') List<RunBlock> get phase2Long; Map<String, String> get phase3; List<RunTest> get tests;
/// Create a copy of Running
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunningCopyWith<Running> get copyWith => _$RunningCopyWithImpl<Running>(this as Running, _$identity);

  /// Serializes this Running to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Running;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Running&&const DeepCollectionEquality().equals(other.phase1, _this.phase1)&&const DeepCollectionEquality().equals(other.phase2Intervals, _this.phase2Intervals)&&const DeepCollectionEquality().equals(other.phase2Long, _this.phase2Long)&&const DeepCollectionEquality().equals(other.phase3, _this.phase3)&&const DeepCollectionEquality().equals(other.tests, _this.tests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Running;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.phase1),const DeepCollectionEquality().hash(_this.phase2Intervals),const DeepCollectionEquality().hash(_this.phase2Long),const DeepCollectionEquality().hash(_this.phase3),const DeepCollectionEquality().hash(_this.tests));
}

@override
String toString() {
  final _this = this as Running;
  return 'Running(phase1: ${_this.phase1}, phase2Intervals: ${_this.phase2Intervals}, phase2Long: ${_this.phase2Long}, phase3: ${_this.phase3}, tests: ${_this.tests})';
}


}

/// @nodoc
abstract mixin class $RunningCopyWith<$Res>  {
  factory $RunningCopyWith(Running value, $Res Function(Running) _then) = _$RunningCopyWithImpl;
@useResult
$Res call({
 List<RunBlock> phase1,@JsonKey(name: 'phase2_intervals') List<RunBlock> phase2Intervals,@JsonKey(name: 'phase2_long') List<RunBlock> phase2Long, Map<String, String> phase3, List<RunTest> tests
});




}
/// @nodoc
class _$RunningCopyWithImpl<$Res>
    implements $RunningCopyWith<$Res> {
  _$RunningCopyWithImpl(this._self, this._then);

  final Running _self;
  final $Res Function(Running) _then;

/// Create a copy of Running
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase1 = null,Object? phase2Intervals = null,Object? phase2Long = null,Object? phase3 = null,Object? tests = null,}) {
  return _then(Running(
phase1: null == phase1 ? _self.phase1 : phase1 // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase2Intervals: null == phase2Intervals ? _self.phase2Intervals : phase2Intervals // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase2Long: null == phase2Long ? _self.phase2Long : phase2Long // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase3: null == phase3 ? _self.phase3 : phase3 // ignore: cast_nullable_to_non_nullable
as Map<String, String>,tests: null == tests ? _self.tests : tests // ignore: cast_nullable_to_non_nullable
as List<RunTest>,
  ));
}

}


/// Adds pattern-matching-related methods to [Running].
extension RunningPatterns on Running {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Running value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Running() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Running value)  $default,){
final _that = this;
switch (_that) {
case _Running():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Running value)?  $default,){
final _that = this;
switch (_that) {
case _Running() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<RunBlock> phase1, @JsonKey(name: 'phase2_intervals')  List<RunBlock> phase2Intervals, @JsonKey(name: 'phase2_long')  List<RunBlock> phase2Long,  Map<String, String> phase3,  List<RunTest> tests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Running() when $default != null:
return $default(_that.phase1,_that.phase2Intervals,_that.phase2Long,_that.phase3,_that.tests);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<RunBlock> phase1, @JsonKey(name: 'phase2_intervals')  List<RunBlock> phase2Intervals, @JsonKey(name: 'phase2_long')  List<RunBlock> phase2Long,  Map<String, String> phase3,  List<RunTest> tests)  $default,) {final _that = this;
switch (_that) {
case _Running():
return $default(_that.phase1,_that.phase2Intervals,_that.phase2Long,_that.phase3,_that.tests);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<RunBlock> phase1, @JsonKey(name: 'phase2_intervals')  List<RunBlock> phase2Intervals, @JsonKey(name: 'phase2_long')  List<RunBlock> phase2Long,  Map<String, String> phase3,  List<RunTest> tests)?  $default,) {final _that = this;
switch (_that) {
case _Running() when $default != null:
return $default(_that.phase1,_that.phase2Intervals,_that.phase2Long,_that.phase3,_that.tests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Running implements Running {
  const _Running({required  List<RunBlock> phase1, @JsonKey(name: 'phase2_intervals') required  List<RunBlock> phase2Intervals, @JsonKey(name: 'phase2_long') required  List<RunBlock> phase2Long, required  Map<String, String> phase3,  List<RunTest> tests = const []}): _phase1 = phase1,_phase2Intervals = phase2Intervals,_phase2Long = phase2Long,_phase3 = phase3,_tests = tests;
  factory _Running.fromJson(Map<String, dynamic> json) => _$RunningFromJson(json);

 final  List<RunBlock> _phase1;
@override List<RunBlock> get phase1 {
  if (_phase1 is EqualUnmodifiableListView) return _phase1;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phase1);
}

 final  List<RunBlock> _phase2Intervals;
@override@JsonKey(name: 'phase2_intervals') List<RunBlock> get phase2Intervals {
  if (_phase2Intervals is EqualUnmodifiableListView) return _phase2Intervals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phase2Intervals);
}

 final  List<RunBlock> _phase2Long;
@override@JsonKey(name: 'phase2_long') List<RunBlock> get phase2Long {
  if (_phase2Long is EqualUnmodifiableListView) return _phase2Long;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phase2Long);
}

 final  Map<String, String> _phase3;
@override Map<String, String> get phase3 {
  if (_phase3 is EqualUnmodifiableMapView) return _phase3;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_phase3);
}

 final  List<RunTest> _tests;
@override@JsonKey() List<RunTest> get tests {
  if (_tests is EqualUnmodifiableListView) return _tests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tests);
}


/// Create a copy of Running
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunningCopyWith<_Running> get copyWith => __$RunningCopyWithImpl<_Running>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunningToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Running&&const DeepCollectionEquality().equals(other.phase1, _phase1)&&const DeepCollectionEquality().equals(other.phase2Intervals, _phase2Intervals)&&const DeepCollectionEquality().equals(other.phase2Long, _phase2Long)&&const DeepCollectionEquality().equals(other.phase3, _phase3)&&const DeepCollectionEquality().equals(other.tests, _tests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_phase1),const DeepCollectionEquality().hash(_phase2Intervals),const DeepCollectionEquality().hash(_phase2Long),const DeepCollectionEquality().hash(_phase3),const DeepCollectionEquality().hash(_tests));
}

@override
String toString() {
    return 'Running(phase1: $phase1, phase2Intervals: $phase2Intervals, phase2Long: $phase2Long, phase3: $phase3, tests: $tests)';
}


}

/// @nodoc
abstract mixin class _$RunningCopyWith<$Res> implements $RunningCopyWith<$Res> {
  factory _$RunningCopyWith(_Running value, $Res Function(_Running) _then) = __$RunningCopyWithImpl;
@override @useResult
$Res call({
 List<RunBlock> phase1,@JsonKey(name: 'phase2_intervals') List<RunBlock> phase2Intervals,@JsonKey(name: 'phase2_long') List<RunBlock> phase2Long, Map<String, String> phase3, List<RunTest> tests
});




}
/// @nodoc
class __$RunningCopyWithImpl<$Res>
    implements _$RunningCopyWith<$Res> {
  __$RunningCopyWithImpl(this._self, this._then);

  final _Running _self;
  final $Res Function(_Running) _then;

/// Create a copy of Running
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase1 = null,Object? phase2Intervals = null,Object? phase2Long = null,Object? phase3 = null,Object? tests = null,}) {
  return _then(_Running(
phase1: null == phase1 ? _self._phase1 : phase1 // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase2Intervals: null == phase2Intervals ? _self._phase2Intervals : phase2Intervals // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase2Long: null == phase2Long ? _self._phase2Long : phase2Long // ignore: cast_nullable_to_non_nullable
as List<RunBlock>,phase3: null == phase3 ? _self._phase3 : phase3 // ignore: cast_nullable_to_non_nullable
as Map<String, String>,tests: null == tests ? _self._tests : tests // ignore: cast_nullable_to_non_nullable
as List<RunTest>,
  ));
}


}


/// @nodoc
mixin _$RunBlock {

 Range get weeks; String? get set; int? get totalMin; Range? get min;
/// Create a copy of RunBlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunBlockCopyWith<RunBlock> get copyWith => _$RunBlockCopyWithImpl<RunBlock>(this as RunBlock, _$identity);

  /// Serializes this RunBlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RunBlock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunBlock&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.set, _this.set) || other.set == _this.set)&&(identical(other.totalMin, _this.totalMin) || other.totalMin == _this.totalMin)&&(identical(other.min, _this.min) || other.min == _this.min));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RunBlock;
  return Object.hash(runtimeType,_this.weeks,_this.set,_this.totalMin,_this.min);
}

@override
String toString() {
  final _this = this as RunBlock;
  return 'RunBlock(weeks: ${_this.weeks}, set: ${_this.set}, totalMin: ${_this.totalMin}, min: ${_this.min})';
}


}

/// @nodoc
abstract mixin class $RunBlockCopyWith<$Res>  {
  factory $RunBlockCopyWith(RunBlock value, $Res Function(RunBlock) _then) = _$RunBlockCopyWithImpl;
@useResult
$Res call({
 Range weeks, String? set, int? totalMin, Range? min
});




}
/// @nodoc
class _$RunBlockCopyWithImpl<$Res>
    implements $RunBlockCopyWith<$Res> {
  _$RunBlockCopyWithImpl(this._self, this._then);

  final RunBlock _self;
  final $Res Function(RunBlock) _then;

/// Create a copy of RunBlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weeks = null,Object? set = freezed,Object? totalMin = freezed,Object? min = freezed,}) {
  return _then(RunBlock(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,set: freezed == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as String?,totalMin: freezed == totalMin ? _self.totalMin : totalMin // ignore: cast_nullable_to_non_nullable
as int?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as Range?,
  ));
}

}


/// Adds pattern-matching-related methods to [RunBlock].
extension RunBlockPatterns on RunBlock {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunBlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunBlock() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunBlock value)  $default,){
final _that = this;
switch (_that) {
case _RunBlock():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunBlock value)?  $default,){
final _that = this;
switch (_that) {
case _RunBlock() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Range weeks,  String? set,  int? totalMin,  Range? min)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunBlock() when $default != null:
return $default(_that.weeks,_that.set,_that.totalMin,_that.min);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Range weeks,  String? set,  int? totalMin,  Range? min)  $default,) {final _that = this;
switch (_that) {
case _RunBlock():
return $default(_that.weeks,_that.set,_that.totalMin,_that.min);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Range weeks,  String? set,  int? totalMin,  Range? min)?  $default,) {final _that = this;
switch (_that) {
case _RunBlock() when $default != null:
return $default(_that.weeks,_that.set,_that.totalMin,_that.min);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunBlock implements RunBlock {
  const _RunBlock({required this.weeks, this.set, this.totalMin, this.min});
  factory _RunBlock.fromJson(Map<String, dynamic> json) => _$RunBlockFromJson(json);

@override final  Range weeks;
@override final  String? set;
@override final  int? totalMin;
@override final  Range? min;

/// Create a copy of RunBlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunBlockCopyWith<_RunBlock> get copyWith => __$RunBlockCopyWithImpl<_RunBlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunBlockToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunBlock&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.set, set) || other.set == set)&&(identical(other.totalMin, totalMin) || other.totalMin == totalMin)&&(identical(other.min, min) || other.min == min));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weeks,set,totalMin,min);
}

@override
String toString() {
    return 'RunBlock(weeks: $weeks, set: $set, totalMin: $totalMin, min: $min)';
}


}

/// @nodoc
abstract mixin class _$RunBlockCopyWith<$Res> implements $RunBlockCopyWith<$Res> {
  factory _$RunBlockCopyWith(_RunBlock value, $Res Function(_RunBlock) _then) = __$RunBlockCopyWithImpl;
@override @useResult
$Res call({
 Range weeks, String? set, int? totalMin, Range? min
});




}
/// @nodoc
class __$RunBlockCopyWithImpl<$Res>
    implements _$RunBlockCopyWith<$Res> {
  __$RunBlockCopyWithImpl(this._self, this._then);

  final _RunBlock _self;
  final $Res Function(_RunBlock) _then;

/// Create a copy of RunBlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weeks = null,Object? set = freezed,Object? totalMin = freezed,Object? min = freezed,}) {
  return _then(_RunBlock(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,set: freezed == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as String?,totalMin: freezed == totalMin ? _self.totalMin : totalMin // ignore: cast_nullable_to_non_nullable
as int?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as Range?,
  ));
}


}


/// @nodoc
mixin _$RunTest {

 int get week; String get target;
/// Create a copy of RunTest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunTestCopyWith<RunTest> get copyWith => _$RunTestCopyWithImpl<RunTest>(this as RunTest, _$identity);

  /// Serializes this RunTest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RunTest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunTest&&(identical(other.week, _this.week) || other.week == _this.week)&&(identical(other.target, _this.target) || other.target == _this.target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RunTest;
  return Object.hash(runtimeType,_this.week,_this.target);
}

@override
String toString() {
  final _this = this as RunTest;
  return 'RunTest(week: ${_this.week}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $RunTestCopyWith<$Res>  {
  factory $RunTestCopyWith(RunTest value, $Res Function(RunTest) _then) = _$RunTestCopyWithImpl;
@useResult
$Res call({
 int week, String target
});




}
/// @nodoc
class _$RunTestCopyWithImpl<$Res>
    implements $RunTestCopyWith<$Res> {
  _$RunTestCopyWithImpl(this._self, this._then);

  final RunTest _self;
  final $Res Function(RunTest) _then;

/// Create a copy of RunTest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? week = null,Object? target = null,}) {
  return _then(RunTest(
week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RunTest].
extension RunTestPatterns on RunTest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunTest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunTest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunTest value)  $default,){
final _that = this;
switch (_that) {
case _RunTest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunTest value)?  $default,){
final _that = this;
switch (_that) {
case _RunTest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int week,  String target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunTest() when $default != null:
return $default(_that.week,_that.target);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int week,  String target)  $default,) {final _that = this;
switch (_that) {
case _RunTest():
return $default(_that.week,_that.target);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int week,  String target)?  $default,) {final _that = this;
switch (_that) {
case _RunTest() when $default != null:
return $default(_that.week,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunTest implements RunTest {
  const _RunTest({required this.week, required this.target});
  factory _RunTest.fromJson(Map<String, dynamic> json) => _$RunTestFromJson(json);

@override final  int week;
@override final  String target;

/// Create a copy of RunTest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunTestCopyWith<_RunTest> get copyWith => __$RunTestCopyWithImpl<_RunTest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunTestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunTest&&(identical(other.week, week) || other.week == week)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,week,target);
}

@override
String toString() {
    return 'RunTest(week: $week, target: $target)';
}


}

/// @nodoc
abstract mixin class _$RunTestCopyWith<$Res> implements $RunTestCopyWith<$Res> {
  factory _$RunTestCopyWith(_RunTest value, $Res Function(_RunTest) _then) = __$RunTestCopyWithImpl;
@override @useResult
$Res call({
 int week, String target
});




}
/// @nodoc
class __$RunTestCopyWithImpl<$Res>
    implements _$RunTestCopyWith<$Res> {
  __$RunTestCopyWithImpl(this._self, this._then);

  final _RunTest _self;
  final $Res Function(_RunTest) _then;

/// Create a copy of RunTest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? week = null,Object? target = null,}) {
  return _then(_RunTest(
week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$NutritionTarget {

 Range get weeks; String get goal; Range get kcal; Range get proteinG; Range get fatG; Range get carbG; Range get fibreG;
/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionTargetCopyWith<NutritionTarget> get copyWith => _$NutritionTargetCopyWithImpl<NutritionTarget>(this as NutritionTarget, _$identity);

  /// Serializes this NutritionTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionTarget&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.carbG, _this.carbG) || other.carbG == _this.carbG)&&(identical(other.fibreG, _this.fibreG) || other.fibreG == _this.fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionTarget;
  return Object.hash(runtimeType,_this.weeks,_this.goal,_this.kcal,_this.proteinG,_this.fatG,_this.carbG,_this.fibreG);
}

@override
String toString() {
  final _this = this as NutritionTarget;
  return 'NutritionTarget(weeks: ${_this.weeks}, goal: ${_this.goal}, kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, fatG: ${_this.fatG}, carbG: ${_this.carbG}, fibreG: ${_this.fibreG})';
}


}

/// @nodoc
abstract mixin class $NutritionTargetCopyWith<$Res>  {
  factory $NutritionTargetCopyWith(NutritionTarget value, $Res Function(NutritionTarget) _then) = _$NutritionTargetCopyWithImpl;
@useResult
$Res call({
 Range weeks, String goal, Range kcal, Range proteinG, Range fatG, Range carbG, Range fibreG
});




}
/// @nodoc
class _$NutritionTargetCopyWithImpl<$Res>
    implements $NutritionTargetCopyWith<$Res> {
  _$NutritionTargetCopyWithImpl(this._self, this._then);

  final NutritionTarget _self;
  final $Res Function(NutritionTarget) _then;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weeks = null,Object? goal = null,Object? kcal = null,Object? proteinG = null,Object? fatG = null,Object? carbG = null,Object? fibreG = null,}) {
  return _then(NutritionTarget(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as Range,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as Range,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as Range,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as Range,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as Range,
  ));
}

}


/// Adds pattern-matching-related methods to [NutritionTarget].
extension NutritionTargetPatterns on NutritionTarget {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionTarget value)  $default,){
final _that = this;
switch (_that) {
case _NutritionTarget():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionTarget value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Range weeks,  String goal,  Range kcal,  Range proteinG,  Range fatG,  Range carbG,  Range fibreG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that.weeks,_that.goal,_that.kcal,_that.proteinG,_that.fatG,_that.carbG,_that.fibreG);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Range weeks,  String goal,  Range kcal,  Range proteinG,  Range fatG,  Range carbG,  Range fibreG)  $default,) {final _that = this;
switch (_that) {
case _NutritionTarget():
return $default(_that.weeks,_that.goal,_that.kcal,_that.proteinG,_that.fatG,_that.carbG,_that.fibreG);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Range weeks,  String goal,  Range kcal,  Range proteinG,  Range fatG,  Range carbG,  Range fibreG)?  $default,) {final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that.weeks,_that.goal,_that.kcal,_that.proteinG,_that.fatG,_that.carbG,_that.fibreG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionTarget implements NutritionTarget {
  const _NutritionTarget({required this.weeks, this.goal = '', required this.kcal, required this.proteinG, required this.fatG, required this.carbG, required this.fibreG});
  factory _NutritionTarget.fromJson(Map<String, dynamic> json) => _$NutritionTargetFromJson(json);

@override final  Range weeks;
@override@JsonKey() final  String goal;
@override final  Range kcal;
@override final  Range proteinG;
@override final  Range fatG;
@override final  Range carbG;
@override final  Range fibreG;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionTargetCopyWith<_NutritionTarget> get copyWith => __$NutritionTargetCopyWithImpl<_NutritionTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionTarget&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.carbG, carbG) || other.carbG == carbG)&&(identical(other.fibreG, fibreG) || other.fibreG == fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weeks,goal,kcal,proteinG,fatG,carbG,fibreG);
}

@override
String toString() {
    return 'NutritionTarget(weeks: $weeks, goal: $goal, kcal: $kcal, proteinG: $proteinG, fatG: $fatG, carbG: $carbG, fibreG: $fibreG)';
}


}

/// @nodoc
abstract mixin class _$NutritionTargetCopyWith<$Res> implements $NutritionTargetCopyWith<$Res> {
  factory _$NutritionTargetCopyWith(_NutritionTarget value, $Res Function(_NutritionTarget) _then) = __$NutritionTargetCopyWithImpl;
@override @useResult
$Res call({
 Range weeks, String goal, Range kcal, Range proteinG, Range fatG, Range carbG, Range fibreG
});




}
/// @nodoc
class __$NutritionTargetCopyWithImpl<$Res>
    implements _$NutritionTargetCopyWith<$Res> {
  __$NutritionTargetCopyWithImpl(this._self, this._then);

  final _NutritionTarget _self;
  final $Res Function(_NutritionTarget) _then;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weeks = null,Object? goal = null,Object? kcal = null,Object? proteinG = null,Object? fatG = null,Object? carbG = null,Object? fibreG = null,}) {
  return _then(_NutritionTarget(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as Range,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as Range,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as Range,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as Range,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as Range,
  ));
}


}


/// @nodoc
mixin _$MaintenanceWeeks {

 List<int> get weeks; int get kcal;
/// Create a copy of MaintenanceWeeks
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceWeeksCopyWith<MaintenanceWeeks> get copyWith => _$MaintenanceWeeksCopyWithImpl<MaintenanceWeeks>(this as MaintenanceWeeks, _$identity);

  /// Serializes this MaintenanceWeeks to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MaintenanceWeeks;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceWeeks&&const DeepCollectionEquality().equals(other.weeks, _this.weeks)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MaintenanceWeeks;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.weeks),_this.kcal);
}

@override
String toString() {
  final _this = this as MaintenanceWeeks;
  return 'MaintenanceWeeks(weeks: ${_this.weeks}, kcal: ${_this.kcal})';
}


}

/// @nodoc
abstract mixin class $MaintenanceWeeksCopyWith<$Res>  {
  factory $MaintenanceWeeksCopyWith(MaintenanceWeeks value, $Res Function(MaintenanceWeeks) _then) = _$MaintenanceWeeksCopyWithImpl;
@useResult
$Res call({
 List<int> weeks, int kcal
});




}
/// @nodoc
class _$MaintenanceWeeksCopyWithImpl<$Res>
    implements $MaintenanceWeeksCopyWith<$Res> {
  _$MaintenanceWeeksCopyWithImpl(this._self, this._then);

  final MaintenanceWeeks _self;
  final $Res Function(MaintenanceWeeks) _then;

/// Create a copy of MaintenanceWeeks
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weeks = null,Object? kcal = null,}) {
  return _then(MaintenanceWeeks(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as List<int>,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MaintenanceWeeks].
extension MaintenanceWeeksPatterns on MaintenanceWeeks {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MaintenanceWeeks value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MaintenanceWeeks() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MaintenanceWeeks value)  $default,){
final _that = this;
switch (_that) {
case _MaintenanceWeeks():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MaintenanceWeeks value)?  $default,){
final _that = this;
switch (_that) {
case _MaintenanceWeeks() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> weeks,  int kcal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MaintenanceWeeks() when $default != null:
return $default(_that.weeks,_that.kcal);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> weeks,  int kcal)  $default,) {final _that = this;
switch (_that) {
case _MaintenanceWeeks():
return $default(_that.weeks,_that.kcal);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> weeks,  int kcal)?  $default,) {final _that = this;
switch (_that) {
case _MaintenanceWeeks() when $default != null:
return $default(_that.weeks,_that.kcal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MaintenanceWeeks implements MaintenanceWeeks {
  const _MaintenanceWeeks({required  List<int> weeks, required this.kcal}): _weeks = weeks;
  factory _MaintenanceWeeks.fromJson(Map<String, dynamic> json) => _$MaintenanceWeeksFromJson(json);

 final  List<int> _weeks;
@override List<int> get weeks {
  if (_weeks is EqualUnmodifiableListView) return _weeks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weeks);
}

@override final  int kcal;

/// Create a copy of MaintenanceWeeks
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceWeeksCopyWith<_MaintenanceWeeks> get copyWith => __$MaintenanceWeeksCopyWithImpl<_MaintenanceWeeks>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MaintenanceWeeksToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaintenanceWeeks&&const DeepCollectionEquality().equals(other.weeks, _weeks)&&(identical(other.kcal, kcal) || other.kcal == kcal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_weeks),kcal);
}

@override
String toString() {
    return 'MaintenanceWeeks(weeks: $weeks, kcal: $kcal)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceWeeksCopyWith<$Res> implements $MaintenanceWeeksCopyWith<$Res> {
  factory _$MaintenanceWeeksCopyWith(_MaintenanceWeeks value, $Res Function(_MaintenanceWeeks) _then) = __$MaintenanceWeeksCopyWithImpl;
@override @useResult
$Res call({
 List<int> weeks, int kcal
});




}
/// @nodoc
class __$MaintenanceWeeksCopyWithImpl<$Res>
    implements _$MaintenanceWeeksCopyWith<$Res> {
  __$MaintenanceWeeksCopyWithImpl(this._self, this._then);

  final _MaintenanceWeeks _self;
  final $Res Function(_MaintenanceWeeks) _then;

/// Create a copy of MaintenanceWeeks
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weeks = null,Object? kcal = null,}) {
  return _then(_MaintenanceWeeks(
weeks: null == weeks ? _self._weeks : weeks // ignore: cast_nullable_to_non_nullable
as List<int>,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DailyTargets {

 double get waterL; double get waterExtraPerTrainingHourL; double? get saltGMax; double? get addedSugarGMax; List<StepTarget> get steps;
/// Create a copy of DailyTargets
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyTargetsCopyWith<DailyTargets> get copyWith => _$DailyTargetsCopyWithImpl<DailyTargets>(this as DailyTargets, _$identity);

  /// Serializes this DailyTargets to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyTargets;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyTargets&&(identical(other.waterL, _this.waterL) || other.waterL == _this.waterL)&&(identical(other.waterExtraPerTrainingHourL, _this.waterExtraPerTrainingHourL) || other.waterExtraPerTrainingHourL == _this.waterExtraPerTrainingHourL)&&(identical(other.saltGMax, _this.saltGMax) || other.saltGMax == _this.saltGMax)&&(identical(other.addedSugarGMax, _this.addedSugarGMax) || other.addedSugarGMax == _this.addedSugarGMax)&&const DeepCollectionEquality().equals(other.steps, _this.steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyTargets;
  return Object.hash(runtimeType,_this.waterL,_this.waterExtraPerTrainingHourL,_this.saltGMax,_this.addedSugarGMax,const DeepCollectionEquality().hash(_this.steps));
}

@override
String toString() {
  final _this = this as DailyTargets;
  return 'DailyTargets(waterL: ${_this.waterL}, waterExtraPerTrainingHourL: ${_this.waterExtraPerTrainingHourL}, saltGMax: ${_this.saltGMax}, addedSugarGMax: ${_this.addedSugarGMax}, steps: ${_this.steps})';
}


}

/// @nodoc
abstract mixin class $DailyTargetsCopyWith<$Res>  {
  factory $DailyTargetsCopyWith(DailyTargets value, $Res Function(DailyTargets) _then) = _$DailyTargetsCopyWithImpl;
@useResult
$Res call({
 double waterL, double waterExtraPerTrainingHourL, double? saltGMax, double? addedSugarGMax, List<StepTarget> steps
});




}
/// @nodoc
class _$DailyTargetsCopyWithImpl<$Res>
    implements $DailyTargetsCopyWith<$Res> {
  _$DailyTargetsCopyWithImpl(this._self, this._then);

  final DailyTargets _self;
  final $Res Function(DailyTargets) _then;

/// Create a copy of DailyTargets
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? waterL = null,Object? waterExtraPerTrainingHourL = null,Object? saltGMax = freezed,Object? addedSugarGMax = freezed,Object? steps = null,}) {
  return _then(DailyTargets(
waterL: null == waterL ? _self.waterL : waterL // ignore: cast_nullable_to_non_nullable
as double,waterExtraPerTrainingHourL: null == waterExtraPerTrainingHourL ? _self.waterExtraPerTrainingHourL : waterExtraPerTrainingHourL // ignore: cast_nullable_to_non_nullable
as double,saltGMax: freezed == saltGMax ? _self.saltGMax : saltGMax // ignore: cast_nullable_to_non_nullable
as double?,addedSugarGMax: freezed == addedSugarGMax ? _self.addedSugarGMax : addedSugarGMax // ignore: cast_nullable_to_non_nullable
as double?,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<StepTarget>,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyTargets].
extension DailyTargetsPatterns on DailyTargets {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyTargets value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyTargets() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyTargets value)  $default,){
final _that = this;
switch (_that) {
case _DailyTargets():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyTargets value)?  $default,){
final _that = this;
switch (_that) {
case _DailyTargets() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double waterL,  double waterExtraPerTrainingHourL,  double? saltGMax,  double? addedSugarGMax,  List<StepTarget> steps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyTargets() when $default != null:
return $default(_that.waterL,_that.waterExtraPerTrainingHourL,_that.saltGMax,_that.addedSugarGMax,_that.steps);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double waterL,  double waterExtraPerTrainingHourL,  double? saltGMax,  double? addedSugarGMax,  List<StepTarget> steps)  $default,) {final _that = this;
switch (_that) {
case _DailyTargets():
return $default(_that.waterL,_that.waterExtraPerTrainingHourL,_that.saltGMax,_that.addedSugarGMax,_that.steps);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double waterL,  double waterExtraPerTrainingHourL,  double? saltGMax,  double? addedSugarGMax,  List<StepTarget> steps)?  $default,) {final _that = this;
switch (_that) {
case _DailyTargets() when $default != null:
return $default(_that.waterL,_that.waterExtraPerTrainingHourL,_that.saltGMax,_that.addedSugarGMax,_that.steps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyTargets implements DailyTargets {
  const _DailyTargets({required this.waterL, this.waterExtraPerTrainingHourL = 0, this.saltGMax, this.addedSugarGMax, required  List<StepTarget> steps}): _steps = steps;
  factory _DailyTargets.fromJson(Map<String, dynamic> json) => _$DailyTargetsFromJson(json);

@override final  double waterL;
@override@JsonKey() final  double waterExtraPerTrainingHourL;
@override final  double? saltGMax;
@override final  double? addedSugarGMax;
 final  List<StepTarget> _steps;
@override List<StepTarget> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}


/// Create a copy of DailyTargets
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyTargetsCopyWith<_DailyTargets> get copyWith => __$DailyTargetsCopyWithImpl<_DailyTargets>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyTargetsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyTargets&&(identical(other.waterL, waterL) || other.waterL == waterL)&&(identical(other.waterExtraPerTrainingHourL, waterExtraPerTrainingHourL) || other.waterExtraPerTrainingHourL == waterExtraPerTrainingHourL)&&(identical(other.saltGMax, saltGMax) || other.saltGMax == saltGMax)&&(identical(other.addedSugarGMax, addedSugarGMax) || other.addedSugarGMax == addedSugarGMax)&&const DeepCollectionEquality().equals(other.steps, _steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,waterL,waterExtraPerTrainingHourL,saltGMax,addedSugarGMax,const DeepCollectionEquality().hash(_steps));
}

@override
String toString() {
    return 'DailyTargets(waterL: $waterL, waterExtraPerTrainingHourL: $waterExtraPerTrainingHourL, saltGMax: $saltGMax, addedSugarGMax: $addedSugarGMax, steps: $steps)';
}


}

/// @nodoc
abstract mixin class _$DailyTargetsCopyWith<$Res> implements $DailyTargetsCopyWith<$Res> {
  factory _$DailyTargetsCopyWith(_DailyTargets value, $Res Function(_DailyTargets) _then) = __$DailyTargetsCopyWithImpl;
@override @useResult
$Res call({
 double waterL, double waterExtraPerTrainingHourL, double? saltGMax, double? addedSugarGMax, List<StepTarget> steps
});




}
/// @nodoc
class __$DailyTargetsCopyWithImpl<$Res>
    implements _$DailyTargetsCopyWith<$Res> {
  __$DailyTargetsCopyWithImpl(this._self, this._then);

  final _DailyTargets _self;
  final $Res Function(_DailyTargets) _then;

/// Create a copy of DailyTargets
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? waterL = null,Object? waterExtraPerTrainingHourL = null,Object? saltGMax = freezed,Object? addedSugarGMax = freezed,Object? steps = null,}) {
  return _then(_DailyTargets(
waterL: null == waterL ? _self.waterL : waterL // ignore: cast_nullable_to_non_nullable
as double,waterExtraPerTrainingHourL: null == waterExtraPerTrainingHourL ? _self.waterExtraPerTrainingHourL : waterExtraPerTrainingHourL // ignore: cast_nullable_to_non_nullable
as double,saltGMax: freezed == saltGMax ? _self.saltGMax : saltGMax // ignore: cast_nullable_to_non_nullable
as double?,addedSugarGMax: freezed == addedSugarGMax ? _self.addedSugarGMax : addedSugarGMax // ignore: cast_nullable_to_non_nullable
as double?,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<StepTarget>,
  ));
}


}


/// @nodoc
mixin _$StepTarget {

 Range get weeks; int get steps;
/// Create a copy of StepTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepTargetCopyWith<StepTarget> get copyWith => _$StepTargetCopyWithImpl<StepTarget>(this as StepTarget, _$identity);

  /// Serializes this StepTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StepTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepTarget&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.steps, _this.steps) || other.steps == _this.steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StepTarget;
  return Object.hash(runtimeType,_this.weeks,_this.steps);
}

@override
String toString() {
  final _this = this as StepTarget;
  return 'StepTarget(weeks: ${_this.weeks}, steps: ${_this.steps})';
}


}

/// @nodoc
abstract mixin class $StepTargetCopyWith<$Res>  {
  factory $StepTargetCopyWith(StepTarget value, $Res Function(StepTarget) _then) = _$StepTargetCopyWithImpl;
@useResult
$Res call({
 Range weeks, int steps
});




}
/// @nodoc
class _$StepTargetCopyWithImpl<$Res>
    implements $StepTargetCopyWith<$Res> {
  _$StepTargetCopyWithImpl(this._self, this._then);

  final StepTarget _self;
  final $Res Function(StepTarget) _then;

/// Create a copy of StepTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weeks = null,Object? steps = null,}) {
  return _then(StepTarget(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StepTarget].
extension StepTargetPatterns on StepTarget {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepTarget() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepTarget value)  $default,){
final _that = this;
switch (_that) {
case _StepTarget():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepTarget value)?  $default,){
final _that = this;
switch (_that) {
case _StepTarget() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Range weeks,  int steps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StepTarget() when $default != null:
return $default(_that.weeks,_that.steps);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Range weeks,  int steps)  $default,) {final _that = this;
switch (_that) {
case _StepTarget():
return $default(_that.weeks,_that.steps);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Range weeks,  int steps)?  $default,) {final _that = this;
switch (_that) {
case _StepTarget() when $default != null:
return $default(_that.weeks,_that.steps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StepTarget implements StepTarget {
  const _StepTarget({required this.weeks, required this.steps});
  factory _StepTarget.fromJson(Map<String, dynamic> json) => _$StepTargetFromJson(json);

@override final  Range weeks;
@override final  int steps;

/// Create a copy of StepTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepTargetCopyWith<_StepTarget> get copyWith => __$StepTargetCopyWithImpl<_StepTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StepTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepTarget&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.steps, steps) || other.steps == steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weeks,steps);
}

@override
String toString() {
    return 'StepTarget(weeks: $weeks, steps: $steps)';
}


}

/// @nodoc
abstract mixin class _$StepTargetCopyWith<$Res> implements $StepTargetCopyWith<$Res> {
  factory _$StepTargetCopyWith(_StepTarget value, $Res Function(_StepTarget) _then) = __$StepTargetCopyWithImpl;
@override @useResult
$Res call({
 Range weeks, int steps
});




}
/// @nodoc
class __$StepTargetCopyWithImpl<$Res>
    implements _$StepTargetCopyWith<$Res> {
  __$StepTargetCopyWithImpl(this._self, this._then);

  final _StepTarget _self;
  final $Res Function(_StepTarget) _then;

/// Create a copy of StepTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weeks = null,Object? steps = null,}) {
  return _then(_StepTarget(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as Range,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MealSlot {

 String get time;
/// Create a copy of MealSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealSlotCopyWith<MealSlot> get copyWith => _$MealSlotCopyWithImpl<MealSlot>(this as MealSlot, _$identity);

  /// Serializes this MealSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealSlot&&(identical(other.time, _this.time) || other.time == _this.time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealSlot;
  return Object.hash(runtimeType,_this.time);
}

@override
String toString() {
  final _this = this as MealSlot;
  return 'MealSlot(time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $MealSlotCopyWith<$Res>  {
  factory $MealSlotCopyWith(MealSlot value, $Res Function(MealSlot) _then) = _$MealSlotCopyWithImpl;
@useResult
$Res call({
 String time
});




}
/// @nodoc
class _$MealSlotCopyWithImpl<$Res>
    implements $MealSlotCopyWith<$Res> {
  _$MealSlotCopyWithImpl(this._self, this._then);

  final MealSlot _self;
  final $Res Function(MealSlot) _then;

/// Create a copy of MealSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = null,}) {
  return _then(MealSlot(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MealSlot].
extension MealSlotPatterns on MealSlot {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealSlot() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealSlot value)  $default,){
final _that = this;
switch (_that) {
case _MealSlot():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealSlot value)?  $default,){
final _that = this;
switch (_that) {
case _MealSlot() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealSlot() when $default != null:
return $default(_that.time);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String time)  $default,) {final _that = this;
switch (_that) {
case _MealSlot():
return $default(_that.time);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String time)?  $default,) {final _that = this;
switch (_that) {
case _MealSlot() when $default != null:
return $default(_that.time);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealSlot implements MealSlot {
  const _MealSlot({required this.time});
  factory _MealSlot.fromJson(Map<String, dynamic> json) => _$MealSlotFromJson(json);

@override final  String time;

/// Create a copy of MealSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealSlotCopyWith<_MealSlot> get copyWith => __$MealSlotCopyWithImpl<_MealSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealSlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealSlot&&(identical(other.time, time) || other.time == time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,time);
}

@override
String toString() {
    return 'MealSlot(time: $time)';
}


}

/// @nodoc
abstract mixin class _$MealSlotCopyWith<$Res> implements $MealSlotCopyWith<$Res> {
  factory _$MealSlotCopyWith(_MealSlot value, $Res Function(_MealSlot) _then) = __$MealSlotCopyWithImpl;
@override @useResult
$Res call({
 String time
});




}
/// @nodoc
class __$MealSlotCopyWithImpl<$Res>
    implements _$MealSlotCopyWith<$Res> {
  __$MealSlotCopyWithImpl(this._self, this._then);

  final _MealSlot _self;
  final $Res Function(_MealSlot) _then;

/// Create a copy of MealSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = null,}) {
  return _then(_MealSlot(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Food {

 String get name; double get kcal; double get proteinG; double get carbG; double get fatG; double get fibreG;
/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodCopyWith<Food> get copyWith => _$FoodCopyWithImpl<Food>(this as Food, _$identity);

  /// Serializes this Food to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Food;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Food&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbG, _this.carbG) || other.carbG == _this.carbG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.fibreG, _this.fibreG) || other.fibreG == _this.fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Food;
  return Object.hash(runtimeType,_this.name,_this.kcal,_this.proteinG,_this.carbG,_this.fatG,_this.fibreG);
}

@override
String toString() {
  final _this = this as Food;
  return 'Food(name: ${_this.name}, kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbG: ${_this.carbG}, fatG: ${_this.fatG}, fibreG: ${_this.fibreG})';
}


}

/// @nodoc
abstract mixin class $FoodCopyWith<$Res>  {
  factory $FoodCopyWith(Food value, $Res Function(Food) _then) = _$FoodCopyWithImpl;
@useResult
$Res call({
 String name, double kcal, double proteinG, double carbG, double fatG, double fibreG
});




}
/// @nodoc
class _$FoodCopyWithImpl<$Res>
    implements $FoodCopyWith<$Res> {
  _$FoodCopyWithImpl(this._self, this._then);

  final Food _self;
  final $Res Function(Food) _then;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kcal = null,Object? proteinG = null,Object? carbG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(Food(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Food].
extension FoodPatterns on Food {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Food value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Food value)  $default,){
final _that = this;
switch (_that) {
case _Food():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Food value)?  $default,){
final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that.name,_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)  $default,) {final _that = this;
switch (_that) {
case _Food():
return $default(_that.name,_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)?  $default,) {final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that.name,_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Food implements Food {
  const _Food({required this.name, required this.kcal, required this.proteinG, required this.carbG, required this.fatG, required this.fibreG});
  factory _Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);

@override final  String name;
@override final  double kcal;
@override final  double proteinG;
@override final  double carbG;
@override final  double fatG;
@override final  double fibreG;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodCopyWith<_Food> get copyWith => __$FoodCopyWithImpl<_Food>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Food&&(identical(other.name, name) || other.name == name)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbG, carbG) || other.carbG == carbG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.fibreG, fibreG) || other.fibreG == fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,kcal,proteinG,carbG,fatG,fibreG);
}

@override
String toString() {
    return 'Food(name: $name, kcal: $kcal, proteinG: $proteinG, carbG: $carbG, fatG: $fatG, fibreG: $fibreG)';
}


}

/// @nodoc
abstract mixin class _$FoodCopyWith<$Res> implements $FoodCopyWith<$Res> {
  factory _$FoodCopyWith(_Food value, $Res Function(_Food) _then) = __$FoodCopyWithImpl;
@override @useResult
$Res call({
 String name, double kcal, double proteinG, double carbG, double fatG, double fibreG
});




}
/// @nodoc
class __$FoodCopyWithImpl<$Res>
    implements _$FoodCopyWith<$Res> {
  __$FoodCopyWithImpl(this._self, this._then);

  final _Food _self;
  final $Res Function(_Food) _then;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kcal = null,Object? proteinG = null,Object? carbG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(_Food(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$Macros {

 double get kcal; double get proteinG; double get carbG; double get fatG; double get fibreG;
/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MacrosCopyWith<Macros> get copyWith => _$MacrosCopyWithImpl<Macros>(this as Macros, _$identity);

  /// Serializes this Macros to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Macros;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Macros&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbG, _this.carbG) || other.carbG == _this.carbG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.fibreG, _this.fibreG) || other.fibreG == _this.fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Macros;
  return Object.hash(runtimeType,_this.kcal,_this.proteinG,_this.carbG,_this.fatG,_this.fibreG);
}

@override
String toString() {
  final _this = this as Macros;
  return 'Macros(kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbG: ${_this.carbG}, fatG: ${_this.fatG}, fibreG: ${_this.fibreG})';
}


}

/// @nodoc
abstract mixin class $MacrosCopyWith<$Res>  {
  factory $MacrosCopyWith(Macros value, $Res Function(Macros) _then) = _$MacrosCopyWithImpl;
@useResult
$Res call({
 double kcal, double proteinG, double carbG, double fatG, double fibreG
});




}
/// @nodoc
class _$MacrosCopyWithImpl<$Res>
    implements $MacrosCopyWith<$Res> {
  _$MacrosCopyWithImpl(this._self, this._then);

  final Macros _self;
  final $Res Function(Macros) _then;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kcal = null,Object? proteinG = null,Object? carbG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(Macros(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Macros].
extension MacrosPatterns on Macros {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Macros value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Macros value)  $default,){
final _that = this;
switch (_that) {
case _Macros():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Macros value)?  $default,){
final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)  $default,) {final _that = this;
switch (_that) {
case _Macros():
return $default(_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double kcal,  double proteinG,  double carbG,  double fatG,  double fibreG)?  $default,) {final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbG,_that.fatG,_that.fibreG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Macros implements Macros {
  const _Macros({required this.kcal, required this.proteinG, required this.carbG, required this.fatG, required this.fibreG});
  factory _Macros.fromJson(Map<String, dynamic> json) => _$MacrosFromJson(json);

@override final  double kcal;
@override final  double proteinG;
@override final  double carbG;
@override final  double fatG;
@override final  double fibreG;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MacrosCopyWith<_Macros> get copyWith => __$MacrosCopyWithImpl<_Macros>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MacrosToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Macros&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbG, carbG) || other.carbG == carbG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.fibreG, fibreG) || other.fibreG == fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kcal,proteinG,carbG,fatG,fibreG);
}

@override
String toString() {
    return 'Macros(kcal: $kcal, proteinG: $proteinG, carbG: $carbG, fatG: $fatG, fibreG: $fibreG)';
}


}

/// @nodoc
abstract mixin class _$MacrosCopyWith<$Res> implements $MacrosCopyWith<$Res> {
  factory _$MacrosCopyWith(_Macros value, $Res Function(_Macros) _then) = __$MacrosCopyWithImpl;
@override @useResult
$Res call({
 double kcal, double proteinG, double carbG, double fatG, double fibreG
});




}
/// @nodoc
class __$MacrosCopyWithImpl<$Res>
    implements _$MacrosCopyWith<$Res> {
  __$MacrosCopyWithImpl(this._self, this._then);

  final _Macros _self;
  final $Res Function(_Macros) _then;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kcal = null,Object? proteinG = null,Object? carbG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(_Macros(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbG: null == carbG ? _self.carbG : carbG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$Supplement {

 String get id; String get name; String get dose; String? get timing; int? get startWeek; String? get condition; String? get cycle; List<String> get stopIf; bool? get optional; String? get note;
/// Create a copy of Supplement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplementCopyWith<Supplement> get copyWith => _$SupplementCopyWithImpl<Supplement>(this as Supplement, _$identity);

  /// Serializes this Supplement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Supplement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Supplement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.timing, _this.timing) || other.timing == _this.timing)&&(identical(other.startWeek, _this.startWeek) || other.startWeek == _this.startWeek)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.cycle, _this.cycle) || other.cycle == _this.cycle)&&const DeepCollectionEquality().equals(other.stopIf, _this.stopIf)&&(identical(other.optional, _this.optional) || other.optional == _this.optional)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Supplement;
  return Object.hash(runtimeType,_this.id,_this.name,_this.dose,_this.timing,_this.startWeek,_this.condition,_this.cycle,const DeepCollectionEquality().hash(_this.stopIf),_this.optional,_this.note);
}

@override
String toString() {
  final _this = this as Supplement;
  return 'Supplement(id: ${_this.id}, name: ${_this.name}, dose: ${_this.dose}, timing: ${_this.timing}, startWeek: ${_this.startWeek}, condition: ${_this.condition}, cycle: ${_this.cycle}, stopIf: ${_this.stopIf}, optional: ${_this.optional}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $SupplementCopyWith<$Res>  {
  factory $SupplementCopyWith(Supplement value, $Res Function(Supplement) _then) = _$SupplementCopyWithImpl;
@useResult
$Res call({
 String id, String name, String dose, String? timing, int? startWeek, String? condition, String? cycle, List<String> stopIf, bool? optional, String? note
});




}
/// @nodoc
class _$SupplementCopyWithImpl<$Res>
    implements $SupplementCopyWith<$Res> {
  _$SupplementCopyWithImpl(this._self, this._then);

  final Supplement _self;
  final $Res Function(Supplement) _then;

/// Create a copy of Supplement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? dose = null,Object? timing = freezed,Object? startWeek = freezed,Object? condition = freezed,Object? cycle = freezed,Object? stopIf = null,Object? optional = freezed,Object? note = freezed,}) {
  return _then(Supplement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,timing: freezed == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as String?,startWeek: freezed == startWeek ? _self.startWeek : startWeek // ignore: cast_nullable_to_non_nullable
as int?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,cycle: freezed == cycle ? _self.cycle : cycle // ignore: cast_nullable_to_non_nullable
as String?,stopIf: null == stopIf ? _self.stopIf : stopIf // ignore: cast_nullable_to_non_nullable
as List<String>,optional: freezed == optional ? _self.optional : optional // ignore: cast_nullable_to_non_nullable
as bool?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Supplement].
extension SupplementPatterns on Supplement {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Supplement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Supplement() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Supplement value)  $default,){
final _that = this;
switch (_that) {
case _Supplement():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Supplement value)?  $default,){
final _that = this;
switch (_that) {
case _Supplement() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String dose,  String? timing,  int? startWeek,  String? condition,  String? cycle,  List<String> stopIf,  bool? optional,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Supplement() when $default != null:
return $default(_that.id,_that.name,_that.dose,_that.timing,_that.startWeek,_that.condition,_that.cycle,_that.stopIf,_that.optional,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String dose,  String? timing,  int? startWeek,  String? condition,  String? cycle,  List<String> stopIf,  bool? optional,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Supplement():
return $default(_that.id,_that.name,_that.dose,_that.timing,_that.startWeek,_that.condition,_that.cycle,_that.stopIf,_that.optional,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String dose,  String? timing,  int? startWeek,  String? condition,  String? cycle,  List<String> stopIf,  bool? optional,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Supplement() when $default != null:
return $default(_that.id,_that.name,_that.dose,_that.timing,_that.startWeek,_that.condition,_that.cycle,_that.stopIf,_that.optional,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Supplement implements Supplement {
  const _Supplement({required this.id, required this.name, required this.dose, this.timing, this.startWeek, this.condition, this.cycle,  List<String> stopIf = const [], this.optional, this.note}): _stopIf = stopIf;
  factory _Supplement.fromJson(Map<String, dynamic> json) => _$SupplementFromJson(json);

@override final  String id;
@override final  String name;
@override final  String dose;
@override final  String? timing;
@override final  int? startWeek;
@override final  String? condition;
@override final  String? cycle;
 final  List<String> _stopIf;
@override@JsonKey() List<String> get stopIf {
  if (_stopIf is EqualUnmodifiableListView) return _stopIf;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stopIf);
}

@override final  bool? optional;
@override final  String? note;

/// Create a copy of Supplement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplementCopyWith<_Supplement> get copyWith => __$SupplementCopyWithImpl<_Supplement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Supplement&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.timing, timing) || other.timing == timing)&&(identical(other.startWeek, startWeek) || other.startWeek == startWeek)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.cycle, cycle) || other.cycle == cycle)&&const DeepCollectionEquality().equals(other.stopIf, _stopIf)&&(identical(other.optional, optional) || other.optional == optional)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,dose,timing,startWeek,condition,cycle,const DeepCollectionEquality().hash(_stopIf),optional,note);
}

@override
String toString() {
    return 'Supplement(id: $id, name: $name, dose: $dose, timing: $timing, startWeek: $startWeek, condition: $condition, cycle: $cycle, stopIf: $stopIf, optional: $optional, note: $note)';
}


}

/// @nodoc
abstract mixin class _$SupplementCopyWith<$Res> implements $SupplementCopyWith<$Res> {
  factory _$SupplementCopyWith(_Supplement value, $Res Function(_Supplement) _then) = __$SupplementCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String dose, String? timing, int? startWeek, String? condition, String? cycle, List<String> stopIf, bool? optional, String? note
});




}
/// @nodoc
class __$SupplementCopyWithImpl<$Res>
    implements _$SupplementCopyWith<$Res> {
  __$SupplementCopyWithImpl(this._self, this._then);

  final _Supplement _self;
  final $Res Function(_Supplement) _then;

/// Create a copy of Supplement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? dose = null,Object? timing = freezed,Object? startWeek = freezed,Object? condition = freezed,Object? cycle = freezed,Object? stopIf = null,Object? optional = freezed,Object? note = freezed,}) {
  return _then(_Supplement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,timing: freezed == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as String?,startWeek: freezed == startWeek ? _self.startWeek : startWeek // ignore: cast_nullable_to_non_nullable
as int?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,cycle: freezed == cycle ? _self.cycle : cycle // ignore: cast_nullable_to_non_nullable
as String?,stopIf: null == stopIf ? _self._stopIf : stopIf // ignore: cast_nullable_to_non_nullable
as List<String>,optional: freezed == optional ? _self.optional : optional // ignore: cast_nullable_to_non_nullable
as bool?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Smoking {

 int get baselinePerDay; String get quitDate; String get quitline;
/// Create a copy of Smoking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmokingCopyWith<Smoking> get copyWith => _$SmokingCopyWithImpl<Smoking>(this as Smoking, _$identity);

  /// Serializes this Smoking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Smoking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Smoking&&(identical(other.baselinePerDay, _this.baselinePerDay) || other.baselinePerDay == _this.baselinePerDay)&&(identical(other.quitDate, _this.quitDate) || other.quitDate == _this.quitDate)&&(identical(other.quitline, _this.quitline) || other.quitline == _this.quitline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Smoking;
  return Object.hash(runtimeType,_this.baselinePerDay,_this.quitDate,_this.quitline);
}

@override
String toString() {
  final _this = this as Smoking;
  return 'Smoking(baselinePerDay: ${_this.baselinePerDay}, quitDate: ${_this.quitDate}, quitline: ${_this.quitline})';
}


}

/// @nodoc
abstract mixin class $SmokingCopyWith<$Res>  {
  factory $SmokingCopyWith(Smoking value, $Res Function(Smoking) _then) = _$SmokingCopyWithImpl;
@useResult
$Res call({
 int baselinePerDay, String quitDate, String quitline
});




}
/// @nodoc
class _$SmokingCopyWithImpl<$Res>
    implements $SmokingCopyWith<$Res> {
  _$SmokingCopyWithImpl(this._self, this._then);

  final Smoking _self;
  final $Res Function(Smoking) _then;

/// Create a copy of Smoking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? baselinePerDay = null,Object? quitDate = null,Object? quitline = null,}) {
  return _then(Smoking(
baselinePerDay: null == baselinePerDay ? _self.baselinePerDay : baselinePerDay // ignore: cast_nullable_to_non_nullable
as int,quitDate: null == quitDate ? _self.quitDate : quitDate // ignore: cast_nullable_to_non_nullable
as String,quitline: null == quitline ? _self.quitline : quitline // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Smoking].
extension SmokingPatterns on Smoking {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Smoking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Smoking() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Smoking value)  $default,){
final _that = this;
switch (_that) {
case _Smoking():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Smoking value)?  $default,){
final _that = this;
switch (_that) {
case _Smoking() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int baselinePerDay,  String quitDate,  String quitline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Smoking() when $default != null:
return $default(_that.baselinePerDay,_that.quitDate,_that.quitline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int baselinePerDay,  String quitDate,  String quitline)  $default,) {final _that = this;
switch (_that) {
case _Smoking():
return $default(_that.baselinePerDay,_that.quitDate,_that.quitline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int baselinePerDay,  String quitDate,  String quitline)?  $default,) {final _that = this;
switch (_that) {
case _Smoking() when $default != null:
return $default(_that.baselinePerDay,_that.quitDate,_that.quitline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Smoking implements Smoking {
  const _Smoking({required this.baselinePerDay, required this.quitDate, required this.quitline});
  factory _Smoking.fromJson(Map<String, dynamic> json) => _$SmokingFromJson(json);

@override final  int baselinePerDay;
@override final  String quitDate;
@override final  String quitline;

/// Create a copy of Smoking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SmokingCopyWith<_Smoking> get copyWith => __$SmokingCopyWithImpl<_Smoking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SmokingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Smoking&&(identical(other.baselinePerDay, baselinePerDay) || other.baselinePerDay == baselinePerDay)&&(identical(other.quitDate, quitDate) || other.quitDate == quitDate)&&(identical(other.quitline, quitline) || other.quitline == quitline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,baselinePerDay,quitDate,quitline);
}

@override
String toString() {
    return 'Smoking(baselinePerDay: $baselinePerDay, quitDate: $quitDate, quitline: $quitline)';
}


}

/// @nodoc
abstract mixin class _$SmokingCopyWith<$Res> implements $SmokingCopyWith<$Res> {
  factory _$SmokingCopyWith(_Smoking value, $Res Function(_Smoking) _then) = __$SmokingCopyWithImpl;
@override @useResult
$Res call({
 int baselinePerDay, String quitDate, String quitline
});




}
/// @nodoc
class __$SmokingCopyWithImpl<$Res>
    implements _$SmokingCopyWith<$Res> {
  __$SmokingCopyWithImpl(this._self, this._then);

  final _Smoking _self;
  final $Res Function(_Smoking) _then;

/// Create a copy of Smoking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? baselinePerDay = null,Object? quitDate = null,Object? quitline = null,}) {
  return _then(_Smoking(
baselinePerDay: null == baselinePerDay ? _self.baselinePerDay : baselinePerDay // ignore: cast_nullable_to_non_nullable
as int,quitDate: null == quitDate ? _self.quitDate : quitDate // ignore: cast_nullable_to_non_nullable
as String,quitline: null == quitline ? _self.quitline : quitline // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Tracking {

 int get checkInEveryDays; PhotoAnalysis get photoAnalysis;
/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrackingCopyWith<Tracking> get copyWith => _$TrackingCopyWithImpl<Tracking>(this as Tracking, _$identity);

  /// Serializes this Tracking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Tracking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tracking&&(identical(other.checkInEveryDays, _this.checkInEveryDays) || other.checkInEveryDays == _this.checkInEveryDays)&&(identical(other.photoAnalysis, _this.photoAnalysis) || other.photoAnalysis == _this.photoAnalysis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Tracking;
  return Object.hash(runtimeType,_this.checkInEveryDays,_this.photoAnalysis);
}

@override
String toString() {
  final _this = this as Tracking;
  return 'Tracking(checkInEveryDays: ${_this.checkInEveryDays}, photoAnalysis: ${_this.photoAnalysis})';
}


}

/// @nodoc
abstract mixin class $TrackingCopyWith<$Res>  {
  factory $TrackingCopyWith(Tracking value, $Res Function(Tracking) _then) = _$TrackingCopyWithImpl;
@useResult
$Res call({
 int checkInEveryDays, PhotoAnalysis photoAnalysis
});


$PhotoAnalysisCopyWith<$Res> get photoAnalysis;

}
/// @nodoc
class _$TrackingCopyWithImpl<$Res>
    implements $TrackingCopyWith<$Res> {
  _$TrackingCopyWithImpl(this._self, this._then);

  final Tracking _self;
  final $Res Function(Tracking) _then;

/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkInEveryDays = null,Object? photoAnalysis = null,}) {
  return _then(Tracking(
checkInEveryDays: null == checkInEveryDays ? _self.checkInEveryDays : checkInEveryDays // ignore: cast_nullable_to_non_nullable
as int,photoAnalysis: null == photoAnalysis ? _self.photoAnalysis : photoAnalysis // ignore: cast_nullable_to_non_nullable
as PhotoAnalysis,
  ));
}
/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoAnalysisCopyWith<$Res> get photoAnalysis {
  
  return $PhotoAnalysisCopyWith<$Res>(_self.photoAnalysis, (value) {
    return _then(_self.copyWith(photoAnalysis: value));
  });
}
}


/// Adds pattern-matching-related methods to [Tracking].
extension TrackingPatterns on Tracking {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tracking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tracking() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tracking value)  $default,){
final _that = this;
switch (_that) {
case _Tracking():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tracking value)?  $default,){
final _that = this;
switch (_that) {
case _Tracking() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int checkInEveryDays,  PhotoAnalysis photoAnalysis)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tracking() when $default != null:
return $default(_that.checkInEveryDays,_that.photoAnalysis);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int checkInEveryDays,  PhotoAnalysis photoAnalysis)  $default,) {final _that = this;
switch (_that) {
case _Tracking():
return $default(_that.checkInEveryDays,_that.photoAnalysis);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int checkInEveryDays,  PhotoAnalysis photoAnalysis)?  $default,) {final _that = this;
switch (_that) {
case _Tracking() when $default != null:
return $default(_that.checkInEveryDays,_that.photoAnalysis);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Tracking implements Tracking {
  const _Tracking({required this.checkInEveryDays, required this.photoAnalysis});
  factory _Tracking.fromJson(Map<String, dynamic> json) => _$TrackingFromJson(json);

@override final  int checkInEveryDays;
@override final  PhotoAnalysis photoAnalysis;

/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrackingCopyWith<_Tracking> get copyWith => __$TrackingCopyWithImpl<_Tracking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrackingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tracking&&(identical(other.checkInEveryDays, checkInEveryDays) || other.checkInEveryDays == checkInEveryDays)&&(identical(other.photoAnalysis, photoAnalysis) || other.photoAnalysis == photoAnalysis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,checkInEveryDays,photoAnalysis);
}

@override
String toString() {
    return 'Tracking(checkInEveryDays: $checkInEveryDays, photoAnalysis: $photoAnalysis)';
}


}

/// @nodoc
abstract mixin class _$TrackingCopyWith<$Res> implements $TrackingCopyWith<$Res> {
  factory _$TrackingCopyWith(_Tracking value, $Res Function(_Tracking) _then) = __$TrackingCopyWithImpl;
@override @useResult
$Res call({
 int checkInEveryDays, PhotoAnalysis photoAnalysis
});


@override $PhotoAnalysisCopyWith<$Res> get photoAnalysis;

}
/// @nodoc
class __$TrackingCopyWithImpl<$Res>
    implements _$TrackingCopyWith<$Res> {
  __$TrackingCopyWithImpl(this._self, this._then);

  final _Tracking _self;
  final $Res Function(_Tracking) _then;

/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkInEveryDays = null,Object? photoAnalysis = null,}) {
  return _then(_Tracking(
checkInEveryDays: null == checkInEveryDays ? _self.checkInEveryDays : checkInEveryDays // ignore: cast_nullable_to_non_nullable
as int,photoAnalysis: null == photoAnalysis ? _self.photoAnalysis : photoAnalysis // ignore: cast_nullable_to_non_nullable
as PhotoAnalysis,
  ));
}

/// Create a copy of Tracking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoAnalysisCopyWith<$Res> get photoAnalysis {
  
  return $PhotoAnalysisCopyWith<$Res>(_self.photoAnalysis, (value) {
    return _then(_self.copyWith(photoAnalysis: value));
  });
}
}


/// @nodoc
mixin _$PhotoAnalysis {

 String get next; String get storeLine;
/// Create a copy of PhotoAnalysis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoAnalysisCopyWith<PhotoAnalysis> get copyWith => _$PhotoAnalysisCopyWithImpl<PhotoAnalysis>(this as PhotoAnalysis, _$identity);

  /// Serializes this PhotoAnalysis to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhotoAnalysis;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAnalysis&&(identical(other.next, _this.next) || other.next == _this.next)&&(identical(other.storeLine, _this.storeLine) || other.storeLine == _this.storeLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhotoAnalysis;
  return Object.hash(runtimeType,_this.next,_this.storeLine);
}

@override
String toString() {
  final _this = this as PhotoAnalysis;
  return 'PhotoAnalysis(next: ${_this.next}, storeLine: ${_this.storeLine})';
}


}

/// @nodoc
abstract mixin class $PhotoAnalysisCopyWith<$Res>  {
  factory $PhotoAnalysisCopyWith(PhotoAnalysis value, $Res Function(PhotoAnalysis) _then) = _$PhotoAnalysisCopyWithImpl;
@useResult
$Res call({
 String next, String storeLine
});




}
/// @nodoc
class _$PhotoAnalysisCopyWithImpl<$Res>
    implements $PhotoAnalysisCopyWith<$Res> {
  _$PhotoAnalysisCopyWithImpl(this._self, this._then);

  final PhotoAnalysis _self;
  final $Res Function(PhotoAnalysis) _then;

/// Create a copy of PhotoAnalysis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? next = null,Object? storeLine = null,}) {
  return _then(PhotoAnalysis(
next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String,storeLine: null == storeLine ? _self.storeLine : storeLine // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoAnalysis].
extension PhotoAnalysisPatterns on PhotoAnalysis {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoAnalysis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoAnalysis() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoAnalysis value)  $default,){
final _that = this;
switch (_that) {
case _PhotoAnalysis():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoAnalysis value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoAnalysis() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String next,  String storeLine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoAnalysis() when $default != null:
return $default(_that.next,_that.storeLine);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String next,  String storeLine)  $default,) {final _that = this;
switch (_that) {
case _PhotoAnalysis():
return $default(_that.next,_that.storeLine);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String next,  String storeLine)?  $default,) {final _that = this;
switch (_that) {
case _PhotoAnalysis() when $default != null:
return $default(_that.next,_that.storeLine);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoAnalysis implements PhotoAnalysis {
  const _PhotoAnalysis({required this.next, this.storeLine = ''});
  factory _PhotoAnalysis.fromJson(Map<String, dynamic> json) => _$PhotoAnalysisFromJson(json);

@override final  String next;
@override@JsonKey() final  String storeLine;

/// Create a copy of PhotoAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoAnalysisCopyWith<_PhotoAnalysis> get copyWith => __$PhotoAnalysisCopyWithImpl<_PhotoAnalysis>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoAnalysisToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoAnalysis&&(identical(other.next, next) || other.next == next)&&(identical(other.storeLine, storeLine) || other.storeLine == storeLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,next,storeLine);
}

@override
String toString() {
    return 'PhotoAnalysis(next: $next, storeLine: $storeLine)';
}


}

/// @nodoc
abstract mixin class _$PhotoAnalysisCopyWith<$Res> implements $PhotoAnalysisCopyWith<$Res> {
  factory _$PhotoAnalysisCopyWith(_PhotoAnalysis value, $Res Function(_PhotoAnalysis) _then) = __$PhotoAnalysisCopyWithImpl;
@override @useResult
$Res call({
 String next, String storeLine
});




}
/// @nodoc
class __$PhotoAnalysisCopyWithImpl<$Res>
    implements _$PhotoAnalysisCopyWith<$Res> {
  __$PhotoAnalysisCopyWithImpl(this._self, this._then);

  final _PhotoAnalysis _self;
  final $Res Function(_PhotoAnalysis) _then;

/// Create a copy of PhotoAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? next = null,Object? storeLine = null,}) {
  return _then(_PhotoAnalysis(
next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String,storeLine: null == storeLine ? _self.storeLine : storeLine // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AdjustmentRule {

 String? get phase;@JsonKey(name: 'if') String get condition;@JsonKey(name: 'then') String get action;
/// Create a copy of AdjustmentRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdjustmentRuleCopyWith<AdjustmentRule> get copyWith => _$AdjustmentRuleCopyWithImpl<AdjustmentRule>(this as AdjustmentRule, _$identity);

  /// Serializes this AdjustmentRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdjustmentRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdjustmentRule&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.action, _this.action) || other.action == _this.action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdjustmentRule;
  return Object.hash(runtimeType,_this.phase,_this.condition,_this.action);
}

@override
String toString() {
  final _this = this as AdjustmentRule;
  return 'AdjustmentRule(phase: ${_this.phase}, condition: ${_this.condition}, action: ${_this.action})';
}


}

/// @nodoc
abstract mixin class $AdjustmentRuleCopyWith<$Res>  {
  factory $AdjustmentRuleCopyWith(AdjustmentRule value, $Res Function(AdjustmentRule) _then) = _$AdjustmentRuleCopyWithImpl;
@useResult
$Res call({
 String? phase,@JsonKey(name: 'if') String condition,@JsonKey(name: 'then') String action
});




}
/// @nodoc
class _$AdjustmentRuleCopyWithImpl<$Res>
    implements $AdjustmentRuleCopyWith<$Res> {
  _$AdjustmentRuleCopyWithImpl(this._self, this._then);

  final AdjustmentRule _self;
  final $Res Function(AdjustmentRule) _then;

/// Create a copy of AdjustmentRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = freezed,Object? condition = null,Object? action = null,}) {
  return _then(AdjustmentRule(
phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as String?,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AdjustmentRule].
extension AdjustmentRulePatterns on AdjustmentRule {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdjustmentRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdjustmentRule() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdjustmentRule value)  $default,){
final _that = this;
switch (_that) {
case _AdjustmentRule():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdjustmentRule value)?  $default,){
final _that = this;
switch (_that) {
case _AdjustmentRule() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? phase, @JsonKey(name: 'if')  String condition, @JsonKey(name: 'then')  String action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdjustmentRule() when $default != null:
return $default(_that.phase,_that.condition,_that.action);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? phase, @JsonKey(name: 'if')  String condition, @JsonKey(name: 'then')  String action)  $default,) {final _that = this;
switch (_that) {
case _AdjustmentRule():
return $default(_that.phase,_that.condition,_that.action);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? phase, @JsonKey(name: 'if')  String condition, @JsonKey(name: 'then')  String action)?  $default,) {final _that = this;
switch (_that) {
case _AdjustmentRule() when $default != null:
return $default(_that.phase,_that.condition,_that.action);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdjustmentRule implements AdjustmentRule {
  const _AdjustmentRule({this.phase, @JsonKey(name: 'if') required this.condition, @JsonKey(name: 'then') required this.action});
  factory _AdjustmentRule.fromJson(Map<String, dynamic> json) => _$AdjustmentRuleFromJson(json);

@override final  String? phase;
@override@JsonKey(name: 'if') final  String condition;
@override@JsonKey(name: 'then') final  String action;

/// Create a copy of AdjustmentRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdjustmentRuleCopyWith<_AdjustmentRule> get copyWith => __$AdjustmentRuleCopyWithImpl<_AdjustmentRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdjustmentRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdjustmentRule&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.action, action) || other.action == action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phase,condition,action);
}

@override
String toString() {
    return 'AdjustmentRule(phase: $phase, condition: $condition, action: $action)';
}


}

/// @nodoc
abstract mixin class _$AdjustmentRuleCopyWith<$Res> implements $AdjustmentRuleCopyWith<$Res> {
  factory _$AdjustmentRuleCopyWith(_AdjustmentRule value, $Res Function(_AdjustmentRule) _then) = __$AdjustmentRuleCopyWithImpl;
@override @useResult
$Res call({
 String? phase,@JsonKey(name: 'if') String condition,@JsonKey(name: 'then') String action
});




}
/// @nodoc
class __$AdjustmentRuleCopyWithImpl<$Res>
    implements _$AdjustmentRuleCopyWith<$Res> {
  __$AdjustmentRuleCopyWithImpl(this._self, this._then);

  final _AdjustmentRule _self;
  final $Res Function(_AdjustmentRule) _then;

/// Create a copy of AdjustmentRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = freezed,Object? condition = null,Object? action = null,}) {
  return _then(_AdjustmentRule(
phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as String?,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
