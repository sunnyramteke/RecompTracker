// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExerciseLibrary {

 Map<String, LibraryExercise> get exercises;
/// Create a copy of ExerciseLibrary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseLibraryCopyWith<ExerciseLibrary> get copyWith => _$ExerciseLibraryCopyWithImpl<ExerciseLibrary>(this as ExerciseLibrary, _$identity);

  /// Serializes this ExerciseLibrary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseLibrary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseLibrary&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseLibrary;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as ExerciseLibrary;
  return 'ExerciseLibrary(exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $ExerciseLibraryCopyWith<$Res>  {
  factory $ExerciseLibraryCopyWith(ExerciseLibrary value, $Res Function(ExerciseLibrary) _then) = _$ExerciseLibraryCopyWithImpl;
@useResult
$Res call({
 Map<String, LibraryExercise> exercises
});




}
/// @nodoc
class _$ExerciseLibraryCopyWithImpl<$Res>
    implements $ExerciseLibraryCopyWith<$Res> {
  _$ExerciseLibraryCopyWithImpl(this._self, this._then);

  final ExerciseLibrary _self;
  final $Res Function(ExerciseLibrary) _then;

/// Create a copy of ExerciseLibrary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exercises = null,}) {
  return _then(ExerciseLibrary(
exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as Map<String, LibraryExercise>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseLibrary].
extension ExerciseLibraryPatterns on ExerciseLibrary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseLibrary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseLibrary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseLibrary value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseLibrary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseLibrary value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseLibrary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, LibraryExercise> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseLibrary() when $default != null:
return $default(_that.exercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, LibraryExercise> exercises)  $default,) {final _that = this;
switch (_that) {
case _ExerciseLibrary():
return $default(_that.exercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, LibraryExercise> exercises)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseLibrary() when $default != null:
return $default(_that.exercises);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExerciseLibrary implements ExerciseLibrary {
  const _ExerciseLibrary({required  Map<String, LibraryExercise> exercises}): _exercises = exercises;
  factory _ExerciseLibrary.fromJson(Map<String, dynamic> json) => _$ExerciseLibraryFromJson(json);

 final  Map<String, LibraryExercise> _exercises;
@override Map<String, LibraryExercise> get exercises {
  if (_exercises is EqualUnmodifiableMapView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_exercises);
}


/// Create a copy of ExerciseLibrary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseLibraryCopyWith<_ExerciseLibrary> get copyWith => __$ExerciseLibraryCopyWithImpl<_ExerciseLibrary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseLibraryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseLibrary&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'ExerciseLibrary(exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$ExerciseLibraryCopyWith<$Res> implements $ExerciseLibraryCopyWith<$Res> {
  factory _$ExerciseLibraryCopyWith(_ExerciseLibrary value, $Res Function(_ExerciseLibrary) _then) = __$ExerciseLibraryCopyWithImpl;
@override @useResult
$Res call({
 Map<String, LibraryExercise> exercises
});




}
/// @nodoc
class __$ExerciseLibraryCopyWithImpl<$Res>
    implements _$ExerciseLibraryCopyWith<$Res> {
  __$ExerciseLibraryCopyWithImpl(this._self, this._then);

  final _ExerciseLibrary _self;
  final $Res Function(_ExerciseLibrary) _then;

/// Create a copy of ExerciseLibrary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exercises = null,}) {
  return _then(_ExerciseLibrary(
exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as Map<String, LibraryExercise>,
  ));
}


}


/// @nodoc
mixin _$LibraryExercise {

 String get id; ContentSource? get source; List<String> get images; List<String> get primaryMuscles; List<String> get secondaryMuscles; String? get level; List<String> get instructions; List<String> get cues; List<String> get mistakes;
/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryExerciseCopyWith<LibraryExercise> get copyWith => _$LibraryExerciseCopyWithImpl<LibraryExercise>(this as LibraryExercise, _$identity);

  /// Serializes this LibraryExercise to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LibraryExercise;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryExercise&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.primaryMuscles, _this.primaryMuscles)&&const DeepCollectionEquality().equals(other.secondaryMuscles, _this.secondaryMuscles)&&(identical(other.level, _this.level) || other.level == _this.level)&&const DeepCollectionEquality().equals(other.instructions, _this.instructions)&&const DeepCollectionEquality().equals(other.cues, _this.cues)&&const DeepCollectionEquality().equals(other.mistakes, _this.mistakes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LibraryExercise;
  return Object.hash(runtimeType,_this.id,_this.source,const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.primaryMuscles),const DeepCollectionEquality().hash(_this.secondaryMuscles),_this.level,const DeepCollectionEquality().hash(_this.instructions),const DeepCollectionEquality().hash(_this.cues),const DeepCollectionEquality().hash(_this.mistakes));
}

@override
String toString() {
  final _this = this as LibraryExercise;
  return 'LibraryExercise(id: ${_this.id}, source: ${_this.source}, images: ${_this.images}, primaryMuscles: ${_this.primaryMuscles}, secondaryMuscles: ${_this.secondaryMuscles}, level: ${_this.level}, instructions: ${_this.instructions}, cues: ${_this.cues}, mistakes: ${_this.mistakes})';
}


}

/// @nodoc
abstract mixin class $LibraryExerciseCopyWith<$Res>  {
  factory $LibraryExerciseCopyWith(LibraryExercise value, $Res Function(LibraryExercise) _then) = _$LibraryExerciseCopyWithImpl;
@useResult
$Res call({
 String id, ContentSource? source, List<String> images, List<String> primaryMuscles, List<String> secondaryMuscles, String? level, List<String> instructions, List<String> cues, List<String> mistakes
});


$ContentSourceCopyWith<$Res>? get source;

}
/// @nodoc
class _$LibraryExerciseCopyWithImpl<$Res>
    implements $LibraryExerciseCopyWith<$Res> {
  _$LibraryExerciseCopyWithImpl(this._self, this._then);

  final LibraryExercise _self;
  final $Res Function(LibraryExercise) _then;

/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = freezed,Object? images = null,Object? primaryMuscles = null,Object? secondaryMuscles = null,Object? level = freezed,Object? instructions = null,Object? cues = null,Object? mistakes = null,}) {
  return _then(LibraryExercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ContentSource?,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<String>,primaryMuscles: null == primaryMuscles ? _self.primaryMuscles : primaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,secondaryMuscles: null == secondaryMuscles ? _self.secondaryMuscles : secondaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String?,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as List<String>,cues: null == cues ? _self.cues : cues // ignore: cast_nullable_to_non_nullable
as List<String>,mistakes: null == mistakes ? _self.mistakes : mistakes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $ContentSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryExercise].
extension LibraryExercisePatterns on LibraryExercise {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryExercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryExercise() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryExercise value)  $default,){
final _that = this;
switch (_that) {
case _LibraryExercise():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryExercise value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryExercise() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ContentSource? source,  List<String> images,  List<String> primaryMuscles,  List<String> secondaryMuscles,  String? level,  List<String> instructions,  List<String> cues,  List<String> mistakes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryExercise() when $default != null:
return $default(_that.id,_that.source,_that.images,_that.primaryMuscles,_that.secondaryMuscles,_that.level,_that.instructions,_that.cues,_that.mistakes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ContentSource? source,  List<String> images,  List<String> primaryMuscles,  List<String> secondaryMuscles,  String? level,  List<String> instructions,  List<String> cues,  List<String> mistakes)  $default,) {final _that = this;
switch (_that) {
case _LibraryExercise():
return $default(_that.id,_that.source,_that.images,_that.primaryMuscles,_that.secondaryMuscles,_that.level,_that.instructions,_that.cues,_that.mistakes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ContentSource? source,  List<String> images,  List<String> primaryMuscles,  List<String> secondaryMuscles,  String? level,  List<String> instructions,  List<String> cues,  List<String> mistakes)?  $default,) {final _that = this;
switch (_that) {
case _LibraryExercise() when $default != null:
return $default(_that.id,_that.source,_that.images,_that.primaryMuscles,_that.secondaryMuscles,_that.level,_that.instructions,_that.cues,_that.mistakes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LibraryExercise extends LibraryExercise {
  const _LibraryExercise({required this.id, this.source,  List<String> images = const [],  List<String> primaryMuscles = const [],  List<String> secondaryMuscles = const [], this.level,  List<String> instructions = const [],  List<String> cues = const [],  List<String> mistakes = const []}): _images = images,_primaryMuscles = primaryMuscles,_secondaryMuscles = secondaryMuscles,_instructions = instructions,_cues = cues,_mistakes = mistakes,super._();
  factory _LibraryExercise.fromJson(Map<String, dynamic> json) => _$LibraryExerciseFromJson(json);

@override final  String id;
@override final  ContentSource? source;
 final  List<String> _images;
@override@JsonKey() List<String> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<String> _primaryMuscles;
@override@JsonKey() List<String> get primaryMuscles {
  if (_primaryMuscles is EqualUnmodifiableListView) return _primaryMuscles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_primaryMuscles);
}

 final  List<String> _secondaryMuscles;
@override@JsonKey() List<String> get secondaryMuscles {
  if (_secondaryMuscles is EqualUnmodifiableListView) return _secondaryMuscles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_secondaryMuscles);
}

@override final  String? level;
 final  List<String> _instructions;
@override@JsonKey() List<String> get instructions {
  if (_instructions is EqualUnmodifiableListView) return _instructions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_instructions);
}

 final  List<String> _cues;
@override@JsonKey() List<String> get cues {
  if (_cues is EqualUnmodifiableListView) return _cues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cues);
}

 final  List<String> _mistakes;
@override@JsonKey() List<String> get mistakes {
  if (_mistakes is EqualUnmodifiableListView) return _mistakes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mistakes);
}


/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryExerciseCopyWith<_LibraryExercise> get copyWith => __$LibraryExerciseCopyWithImpl<_LibraryExercise>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LibraryExerciseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryExercise&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.primaryMuscles, _primaryMuscles)&&const DeepCollectionEquality().equals(other.secondaryMuscles, _secondaryMuscles)&&(identical(other.level, level) || other.level == level)&&const DeepCollectionEquality().equals(other.instructions, _instructions)&&const DeepCollectionEquality().equals(other.cues, _cues)&&const DeepCollectionEquality().equals(other.mistakes, _mistakes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,source,const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_primaryMuscles),const DeepCollectionEquality().hash(_secondaryMuscles),level,const DeepCollectionEquality().hash(_instructions),const DeepCollectionEquality().hash(_cues),const DeepCollectionEquality().hash(_mistakes));
}

@override
String toString() {
    return 'LibraryExercise(id: $id, source: $source, images: $images, primaryMuscles: $primaryMuscles, secondaryMuscles: $secondaryMuscles, level: $level, instructions: $instructions, cues: $cues, mistakes: $mistakes)';
}


}

/// @nodoc
abstract mixin class _$LibraryExerciseCopyWith<$Res> implements $LibraryExerciseCopyWith<$Res> {
  factory _$LibraryExerciseCopyWith(_LibraryExercise value, $Res Function(_LibraryExercise) _then) = __$LibraryExerciseCopyWithImpl;
@override @useResult
$Res call({
 String id, ContentSource? source, List<String> images, List<String> primaryMuscles, List<String> secondaryMuscles, String? level, List<String> instructions, List<String> cues, List<String> mistakes
});


@override $ContentSourceCopyWith<$Res>? get source;

}
/// @nodoc
class __$LibraryExerciseCopyWithImpl<$Res>
    implements _$LibraryExerciseCopyWith<$Res> {
  __$LibraryExerciseCopyWithImpl(this._self, this._then);

  final _LibraryExercise _self;
  final $Res Function(_LibraryExercise) _then;

/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = freezed,Object? images = null,Object? primaryMuscles = null,Object? secondaryMuscles = null,Object? level = freezed,Object? instructions = null,Object? cues = null,Object? mistakes = null,}) {
  return _then(_LibraryExercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ContentSource?,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<String>,primaryMuscles: null == primaryMuscles ? _self._primaryMuscles : primaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,secondaryMuscles: null == secondaryMuscles ? _self._secondaryMuscles : secondaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String?,instructions: null == instructions ? _self._instructions : instructions // ignore: cast_nullable_to_non_nullable
as List<String>,cues: null == cues ? _self._cues : cues // ignore: cast_nullable_to_non_nullable
as List<String>,mistakes: null == mistakes ? _self._mistakes : mistakes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of LibraryExercise
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $ContentSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// @nodoc
mixin _$ContentSource {

 String get dataset; String get id; String get match; String? get license;
/// Create a copy of ContentSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentSourceCopyWith<ContentSource> get copyWith => _$ContentSourceCopyWithImpl<ContentSource>(this as ContentSource, _$identity);

  /// Serializes this ContentSource to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentSource&&(identical(other.dataset, _this.dataset) || other.dataset == _this.dataset)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.match, _this.match) || other.match == _this.match)&&(identical(other.license, _this.license) || other.license == _this.license));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentSource;
  return Object.hash(runtimeType,_this.dataset,_this.id,_this.match,_this.license);
}

@override
String toString() {
  final _this = this as ContentSource;
  return 'ContentSource(dataset: ${_this.dataset}, id: ${_this.id}, match: ${_this.match}, license: ${_this.license})';
}


}

/// @nodoc
abstract mixin class $ContentSourceCopyWith<$Res>  {
  factory $ContentSourceCopyWith(ContentSource value, $Res Function(ContentSource) _then) = _$ContentSourceCopyWithImpl;
@useResult
$Res call({
 String dataset, String id, String match, String? license
});




}
/// @nodoc
class _$ContentSourceCopyWithImpl<$Res>
    implements $ContentSourceCopyWith<$Res> {
  _$ContentSourceCopyWithImpl(this._self, this._then);

  final ContentSource _self;
  final $Res Function(ContentSource) _then;

/// Create a copy of ContentSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dataset = null,Object? id = null,Object? match = null,Object? license = freezed,}) {
  return _then(ContentSource(
dataset: null == dataset ? _self.dataset : dataset // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentSource].
extension ContentSourcePatterns on ContentSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentSource value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentSource() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentSource value)  $default,){
final _that = this;
switch (_that) {
case _ContentSource():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentSource value)?  $default,){
final _that = this;
switch (_that) {
case _ContentSource() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dataset,  String id,  String match,  String? license)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentSource() when $default != null:
return $default(_that.dataset,_that.id,_that.match,_that.license);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dataset,  String id,  String match,  String? license)  $default,) {final _that = this;
switch (_that) {
case _ContentSource():
return $default(_that.dataset,_that.id,_that.match,_that.license);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dataset,  String id,  String match,  String? license)?  $default,) {final _that = this;
switch (_that) {
case _ContentSource() when $default != null:
return $default(_that.dataset,_that.id,_that.match,_that.license);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentSource implements ContentSource {
  const _ContentSource({required this.dataset, required this.id, required this.match, this.license});
  factory _ContentSource.fromJson(Map<String, dynamic> json) => _$ContentSourceFromJson(json);

@override final  String dataset;
@override final  String id;
@override final  String match;
@override final  String? license;

/// Create a copy of ContentSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentSourceCopyWith<_ContentSource> get copyWith => __$ContentSourceCopyWithImpl<_ContentSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentSource&&(identical(other.dataset, dataset) || other.dataset == dataset)&&(identical(other.id, id) || other.id == id)&&(identical(other.match, match) || other.match == match)&&(identical(other.license, license) || other.license == license));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dataset,id,match,license);
}

@override
String toString() {
    return 'ContentSource(dataset: $dataset, id: $id, match: $match, license: $license)';
}


}

/// @nodoc
abstract mixin class _$ContentSourceCopyWith<$Res> implements $ContentSourceCopyWith<$Res> {
  factory _$ContentSourceCopyWith(_ContentSource value, $Res Function(_ContentSource) _then) = __$ContentSourceCopyWithImpl;
@override @useResult
$Res call({
 String dataset, String id, String match, String? license
});




}
/// @nodoc
class __$ContentSourceCopyWithImpl<$Res>
    implements _$ContentSourceCopyWith<$Res> {
  __$ContentSourceCopyWithImpl(this._self, this._then);

  final _ContentSource _self;
  final $Res Function(_ContentSource) _then;

/// Create a copy of ContentSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dataset = null,Object? id = null,Object? match = null,Object? license = freezed,}) {
  return _then(_ContentSource(
dataset: null == dataset ? _self.dataset : dataset // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as String,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Recipes {

 Map<String, Ingredient> get ingredients; Map<String, FoodBreakdown> get foods; Map<String, Recipe> get recipes;
/// Create a copy of Recipes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipesCopyWith<Recipes> get copyWith => _$RecipesCopyWithImpl<Recipes>(this as Recipes, _$identity);

  /// Serializes this Recipes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recipes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recipes&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients)&&const DeepCollectionEquality().equals(other.foods, _this.foods)&&const DeepCollectionEquality().equals(other.recipes, _this.recipes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recipes;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.ingredients),const DeepCollectionEquality().hash(_this.foods),const DeepCollectionEquality().hash(_this.recipes));
}

@override
String toString() {
  final _this = this as Recipes;
  return 'Recipes(ingredients: ${_this.ingredients}, foods: ${_this.foods}, recipes: ${_this.recipes})';
}


}

/// @nodoc
abstract mixin class $RecipesCopyWith<$Res>  {
  factory $RecipesCopyWith(Recipes value, $Res Function(Recipes) _then) = _$RecipesCopyWithImpl;
@useResult
$Res call({
 Map<String, Ingredient> ingredients, Map<String, FoodBreakdown> foods, Map<String, Recipe> recipes
});




}
/// @nodoc
class _$RecipesCopyWithImpl<$Res>
    implements $RecipesCopyWith<$Res> {
  _$RecipesCopyWithImpl(this._self, this._then);

  final Recipes _self;
  final $Res Function(Recipes) _then;

/// Create a copy of Recipes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ingredients = null,Object? foods = null,Object? recipes = null,}) {
  return _then(Recipes(
ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as Map<String, Ingredient>,foods: null == foods ? _self.foods : foods // ignore: cast_nullable_to_non_nullable
as Map<String, FoodBreakdown>,recipes: null == recipes ? _self.recipes : recipes // ignore: cast_nullable_to_non_nullable
as Map<String, Recipe>,
  ));
}

}


/// Adds pattern-matching-related methods to [Recipes].
extension RecipesPatterns on Recipes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recipes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recipes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recipes value)  $default,){
final _that = this;
switch (_that) {
case _Recipes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recipes value)?  $default,){
final _that = this;
switch (_that) {
case _Recipes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, Ingredient> ingredients,  Map<String, FoodBreakdown> foods,  Map<String, Recipe> recipes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recipes() when $default != null:
return $default(_that.ingredients,_that.foods,_that.recipes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, Ingredient> ingredients,  Map<String, FoodBreakdown> foods,  Map<String, Recipe> recipes)  $default,) {final _that = this;
switch (_that) {
case _Recipes():
return $default(_that.ingredients,_that.foods,_that.recipes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, Ingredient> ingredients,  Map<String, FoodBreakdown> foods,  Map<String, Recipe> recipes)?  $default,) {final _that = this;
switch (_that) {
case _Recipes() when $default != null:
return $default(_that.ingredients,_that.foods,_that.recipes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recipes implements Recipes {
  const _Recipes({required  Map<String, Ingredient> ingredients, required  Map<String, FoodBreakdown> foods, required  Map<String, Recipe> recipes}): _ingredients = ingredients,_foods = foods,_recipes = recipes;
  factory _Recipes.fromJson(Map<String, dynamic> json) => _$RecipesFromJson(json);

 final  Map<String, Ingredient> _ingredients;
@override Map<String, Ingredient> get ingredients {
  if (_ingredients is EqualUnmodifiableMapView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ingredients);
}

 final  Map<String, FoodBreakdown> _foods;
@override Map<String, FoodBreakdown> get foods {
  if (_foods is EqualUnmodifiableMapView) return _foods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_foods);
}

 final  Map<String, Recipe> _recipes;
@override Map<String, Recipe> get recipes {
  if (_recipes is EqualUnmodifiableMapView) return _recipes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_recipes);
}


/// Create a copy of Recipes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipesCopyWith<_Recipes> get copyWith => __$RecipesCopyWithImpl<_Recipes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recipes&&const DeepCollectionEquality().equals(other.ingredients, _ingredients)&&const DeepCollectionEquality().equals(other.foods, _foods)&&const DeepCollectionEquality().equals(other.recipes, _recipes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ingredients),const DeepCollectionEquality().hash(_foods),const DeepCollectionEquality().hash(_recipes));
}

@override
String toString() {
    return 'Recipes(ingredients: $ingredients, foods: $foods, recipes: $recipes)';
}


}

/// @nodoc
abstract mixin class _$RecipesCopyWith<$Res> implements $RecipesCopyWith<$Res> {
  factory _$RecipesCopyWith(_Recipes value, $Res Function(_Recipes) _then) = __$RecipesCopyWithImpl;
@override @useResult
$Res call({
 Map<String, Ingredient> ingredients, Map<String, FoodBreakdown> foods, Map<String, Recipe> recipes
});




}
/// @nodoc
class __$RecipesCopyWithImpl<$Res>
    implements _$RecipesCopyWith<$Res> {
  __$RecipesCopyWithImpl(this._self, this._then);

  final _Recipes _self;
  final $Res Function(_Recipes) _then;

/// Create a copy of Recipes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ingredients = null,Object? foods = null,Object? recipes = null,}) {
  return _then(_Recipes(
ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as Map<String, Ingredient>,foods: null == foods ? _self._foods : foods // ignore: cast_nullable_to_non_nullable
as Map<String, FoodBreakdown>,recipes: null == recipes ? _self._recipes : recipes // ignore: cast_nullable_to_non_nullable
as Map<String, Recipe>,
  ));
}


}


/// @nodoc
mixin _$Ingredient {

 String get id; String get name; String? get localName; String get category; String get unit; List<int>? get packSizes; int? get looseStep; String? get shelfLife; bool get minor;
/// Create a copy of Ingredient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IngredientCopyWith<Ingredient> get copyWith => _$IngredientCopyWithImpl<Ingredient>(this as Ingredient, _$identity);

  /// Serializes this Ingredient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Ingredient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ingredient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.localName, _this.localName) || other.localName == _this.localName)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&const DeepCollectionEquality().equals(other.packSizes, _this.packSizes)&&(identical(other.looseStep, _this.looseStep) || other.looseStep == _this.looseStep)&&(identical(other.shelfLife, _this.shelfLife) || other.shelfLife == _this.shelfLife)&&(identical(other.minor, _this.minor) || other.minor == _this.minor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Ingredient;
  return Object.hash(runtimeType,_this.id,_this.name,_this.localName,_this.category,_this.unit,const DeepCollectionEquality().hash(_this.packSizes),_this.looseStep,_this.shelfLife,_this.minor);
}

@override
String toString() {
  final _this = this as Ingredient;
  return 'Ingredient(id: ${_this.id}, name: ${_this.name}, localName: ${_this.localName}, category: ${_this.category}, unit: ${_this.unit}, packSizes: ${_this.packSizes}, looseStep: ${_this.looseStep}, shelfLife: ${_this.shelfLife}, minor: ${_this.minor})';
}


}

/// @nodoc
abstract mixin class $IngredientCopyWith<$Res>  {
  factory $IngredientCopyWith(Ingredient value, $Res Function(Ingredient) _then) = _$IngredientCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? localName, String category, String unit, List<int>? packSizes, int? looseStep, String? shelfLife, bool minor
});




}
/// @nodoc
class _$IngredientCopyWithImpl<$Res>
    implements $IngredientCopyWith<$Res> {
  _$IngredientCopyWithImpl(this._self, this._then);

  final Ingredient _self;
  final $Res Function(Ingredient) _then;

/// Create a copy of Ingredient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? localName = freezed,Object? category = null,Object? unit = null,Object? packSizes = freezed,Object? looseStep = freezed,Object? shelfLife = freezed,Object? minor = null,}) {
  return _then(Ingredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,localName: freezed == localName ? _self.localName : localName // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,packSizes: freezed == packSizes ? _self.packSizes : packSizes // ignore: cast_nullable_to_non_nullable
as List<int>?,looseStep: freezed == looseStep ? _self.looseStep : looseStep // ignore: cast_nullable_to_non_nullable
as int?,shelfLife: freezed == shelfLife ? _self.shelfLife : shelfLife // ignore: cast_nullable_to_non_nullable
as String?,minor: null == minor ? _self.minor : minor // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Ingredient].
extension IngredientPatterns on Ingredient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ingredient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ingredient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ingredient value)  $default,){
final _that = this;
switch (_that) {
case _Ingredient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ingredient value)?  $default,){
final _that = this;
switch (_that) {
case _Ingredient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? localName,  String category,  String unit,  List<int>? packSizes,  int? looseStep,  String? shelfLife,  bool minor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ingredient() when $default != null:
return $default(_that.id,_that.name,_that.localName,_that.category,_that.unit,_that.packSizes,_that.looseStep,_that.shelfLife,_that.minor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? localName,  String category,  String unit,  List<int>? packSizes,  int? looseStep,  String? shelfLife,  bool minor)  $default,) {final _that = this;
switch (_that) {
case _Ingredient():
return $default(_that.id,_that.name,_that.localName,_that.category,_that.unit,_that.packSizes,_that.looseStep,_that.shelfLife,_that.minor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? localName,  String category,  String unit,  List<int>? packSizes,  int? looseStep,  String? shelfLife,  bool minor)?  $default,) {final _that = this;
switch (_that) {
case _Ingredient() when $default != null:
return $default(_that.id,_that.name,_that.localName,_that.category,_that.unit,_that.packSizes,_that.looseStep,_that.shelfLife,_that.minor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Ingredient implements Ingredient {
  const _Ingredient({required this.id, required this.name, this.localName, required this.category, required this.unit,  List<int>? packSizes, this.looseStep, this.shelfLife, this.minor = false}): _packSizes = packSizes;
  factory _Ingredient.fromJson(Map<String, dynamic> json) => _$IngredientFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? localName;
@override final  String category;
@override final  String unit;
 final  List<int>? _packSizes;
@override List<int>? get packSizes {
  final value = _packSizes;
  if (value == null) return null;
  if (_packSizes is EqualUnmodifiableListView) return _packSizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? looseStep;
@override final  String? shelfLife;
@override@JsonKey() final  bool minor;

/// Create a copy of Ingredient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IngredientCopyWith<_Ingredient> get copyWith => __$IngredientCopyWithImpl<_Ingredient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IngredientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ingredient&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.localName, localName) || other.localName == localName)&&(identical(other.category, category) || other.category == category)&&(identical(other.unit, unit) || other.unit == unit)&&const DeepCollectionEquality().equals(other.packSizes, _packSizes)&&(identical(other.looseStep, looseStep) || other.looseStep == looseStep)&&(identical(other.shelfLife, shelfLife) || other.shelfLife == shelfLife)&&(identical(other.minor, minor) || other.minor == minor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,localName,category,unit,const DeepCollectionEquality().hash(_packSizes),looseStep,shelfLife,minor);
}

@override
String toString() {
    return 'Ingredient(id: $id, name: $name, localName: $localName, category: $category, unit: $unit, packSizes: $packSizes, looseStep: $looseStep, shelfLife: $shelfLife, minor: $minor)';
}


}

/// @nodoc
abstract mixin class _$IngredientCopyWith<$Res> implements $IngredientCopyWith<$Res> {
  factory _$IngredientCopyWith(_Ingredient value, $Res Function(_Ingredient) _then) = __$IngredientCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? localName, String category, String unit, List<int>? packSizes, int? looseStep, String? shelfLife, bool minor
});




}
/// @nodoc
class __$IngredientCopyWithImpl<$Res>
    implements _$IngredientCopyWith<$Res> {
  __$IngredientCopyWithImpl(this._self, this._then);

  final _Ingredient _self;
  final $Res Function(_Ingredient) _then;

/// Create a copy of Ingredient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? localName = freezed,Object? category = null,Object? unit = null,Object? packSizes = freezed,Object? looseStep = freezed,Object? shelfLife = freezed,Object? minor = null,}) {
  return _then(_Ingredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,localName: freezed == localName ? _self.localName : localName // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,packSizes: freezed == packSizes ? _self._packSizes : packSizes // ignore: cast_nullable_to_non_nullable
as List<int>?,looseStep: freezed == looseStep ? _self.looseStep : looseStep // ignore: cast_nullable_to_non_nullable
as int?,shelfLife: freezed == shelfLife ? _self.shelfLife : shelfLife // ignore: cast_nullable_to_non_nullable
as String?,minor: null == minor ? _self.minor : minor // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$FoodBreakdown {

 String get foodId; List<FoodIngredient> get ingredients; String? get recipeId; String? get prep;
/// Create a copy of FoodBreakdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodBreakdownCopyWith<FoodBreakdown> get copyWith => _$FoodBreakdownCopyWithImpl<FoodBreakdown>(this as FoodBreakdown, _$identity);

  /// Serializes this FoodBreakdown to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FoodBreakdown;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FoodBreakdown&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.prep, _this.prep) || other.prep == _this.prep));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FoodBreakdown;
  return Object.hash(runtimeType,_this.foodId,const DeepCollectionEquality().hash(_this.ingredients),_this.recipeId,_this.prep);
}

@override
String toString() {
  final _this = this as FoodBreakdown;
  return 'FoodBreakdown(foodId: ${_this.foodId}, ingredients: ${_this.ingredients}, recipeId: ${_this.recipeId}, prep: ${_this.prep})';
}


}

/// @nodoc
abstract mixin class $FoodBreakdownCopyWith<$Res>  {
  factory $FoodBreakdownCopyWith(FoodBreakdown value, $Res Function(FoodBreakdown) _then) = _$FoodBreakdownCopyWithImpl;
@useResult
$Res call({
 String foodId, List<FoodIngredient> ingredients, String? recipeId, String? prep
});




}
/// @nodoc
class _$FoodBreakdownCopyWithImpl<$Res>
    implements $FoodBreakdownCopyWith<$Res> {
  _$FoodBreakdownCopyWithImpl(this._self, this._then);

  final FoodBreakdown _self;
  final $Res Function(FoodBreakdown) _then;

/// Create a copy of FoodBreakdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? foodId = null,Object? ingredients = null,Object? recipeId = freezed,Object? prep = freezed,}) {
  return _then(FoodBreakdown(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<FoodIngredient>,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,prep: freezed == prep ? _self.prep : prep // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FoodBreakdown].
extension FoodBreakdownPatterns on FoodBreakdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FoodBreakdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FoodBreakdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FoodBreakdown value)  $default,){
final _that = this;
switch (_that) {
case _FoodBreakdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FoodBreakdown value)?  $default,){
final _that = this;
switch (_that) {
case _FoodBreakdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String foodId,  List<FoodIngredient> ingredients,  String? recipeId,  String? prep)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FoodBreakdown() when $default != null:
return $default(_that.foodId,_that.ingredients,_that.recipeId,_that.prep);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String foodId,  List<FoodIngredient> ingredients,  String? recipeId,  String? prep)  $default,) {final _that = this;
switch (_that) {
case _FoodBreakdown():
return $default(_that.foodId,_that.ingredients,_that.recipeId,_that.prep);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String foodId,  List<FoodIngredient> ingredients,  String? recipeId,  String? prep)?  $default,) {final _that = this;
switch (_that) {
case _FoodBreakdown() when $default != null:
return $default(_that.foodId,_that.ingredients,_that.recipeId,_that.prep);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FoodBreakdown implements FoodBreakdown {
  const _FoodBreakdown({required this.foodId, required  List<FoodIngredient> ingredients, this.recipeId, this.prep}): _ingredients = ingredients;
  factory _FoodBreakdown.fromJson(Map<String, dynamic> json) => _$FoodBreakdownFromJson(json);

@override final  String foodId;
 final  List<FoodIngredient> _ingredients;
@override List<FoodIngredient> get ingredients {
  if (_ingredients is EqualUnmodifiableListView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ingredients);
}

@override final  String? recipeId;
@override final  String? prep;

/// Create a copy of FoodBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodBreakdownCopyWith<_FoodBreakdown> get copyWith => __$FoodBreakdownCopyWithImpl<_FoodBreakdown>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodBreakdownToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FoodBreakdown&&(identical(other.foodId, foodId) || other.foodId == foodId)&&const DeepCollectionEquality().equals(other.ingredients, _ingredients)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.prep, prep) || other.prep == prep));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,foodId,const DeepCollectionEquality().hash(_ingredients),recipeId,prep);
}

@override
String toString() {
    return 'FoodBreakdown(foodId: $foodId, ingredients: $ingredients, recipeId: $recipeId, prep: $prep)';
}


}

/// @nodoc
abstract mixin class _$FoodBreakdownCopyWith<$Res> implements $FoodBreakdownCopyWith<$Res> {
  factory _$FoodBreakdownCopyWith(_FoodBreakdown value, $Res Function(_FoodBreakdown) _then) = __$FoodBreakdownCopyWithImpl;
@override @useResult
$Res call({
 String foodId, List<FoodIngredient> ingredients, String? recipeId, String? prep
});




}
/// @nodoc
class __$FoodBreakdownCopyWithImpl<$Res>
    implements _$FoodBreakdownCopyWith<$Res> {
  __$FoodBreakdownCopyWithImpl(this._self, this._then);

  final _FoodBreakdown _self;
  final $Res Function(_FoodBreakdown) _then;

/// Create a copy of FoodBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? foodId = null,Object? ingredients = null,Object? recipeId = freezed,Object? prep = freezed,}) {
  return _then(_FoodBreakdown(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<FoodIngredient>,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,prep: freezed == prep ? _self.prep : prep // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FoodIngredient {

 String get id; num get qty;
/// Create a copy of FoodIngredient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodIngredientCopyWith<FoodIngredient> get copyWith => _$FoodIngredientCopyWithImpl<FoodIngredient>(this as FoodIngredient, _$identity);

  /// Serializes this FoodIngredient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FoodIngredient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FoodIngredient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.qty, _this.qty) || other.qty == _this.qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FoodIngredient;
  return Object.hash(runtimeType,_this.id,_this.qty);
}

@override
String toString() {
  final _this = this as FoodIngredient;
  return 'FoodIngredient(id: ${_this.id}, qty: ${_this.qty})';
}


}

/// @nodoc
abstract mixin class $FoodIngredientCopyWith<$Res>  {
  factory $FoodIngredientCopyWith(FoodIngredient value, $Res Function(FoodIngredient) _then) = _$FoodIngredientCopyWithImpl;
@useResult
$Res call({
 String id, num qty
});




}
/// @nodoc
class _$FoodIngredientCopyWithImpl<$Res>
    implements $FoodIngredientCopyWith<$Res> {
  _$FoodIngredientCopyWithImpl(this._self, this._then);

  final FoodIngredient _self;
  final $Res Function(FoodIngredient) _then;

/// Create a copy of FoodIngredient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? qty = null,}) {
  return _then(FoodIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [FoodIngredient].
extension FoodIngredientPatterns on FoodIngredient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FoodIngredient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FoodIngredient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FoodIngredient value)  $default,){
final _that = this;
switch (_that) {
case _FoodIngredient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FoodIngredient value)?  $default,){
final _that = this;
switch (_that) {
case _FoodIngredient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  num qty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FoodIngredient() when $default != null:
return $default(_that.id,_that.qty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  num qty)  $default,) {final _that = this;
switch (_that) {
case _FoodIngredient():
return $default(_that.id,_that.qty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  num qty)?  $default,) {final _that = this;
switch (_that) {
case _FoodIngredient() when $default != null:
return $default(_that.id,_that.qty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FoodIngredient implements FoodIngredient {
  const _FoodIngredient({required this.id, required this.qty});
  factory _FoodIngredient.fromJson(Map<String, dynamic> json) => _$FoodIngredientFromJson(json);

@override final  String id;
@override final  num qty;

/// Create a copy of FoodIngredient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodIngredientCopyWith<_FoodIngredient> get copyWith => __$FoodIngredientCopyWithImpl<_FoodIngredient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodIngredientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FoodIngredient&&(identical(other.id, id) || other.id == id)&&(identical(other.qty, qty) || other.qty == qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,qty);
}

@override
String toString() {
    return 'FoodIngredient(id: $id, qty: $qty)';
}


}

/// @nodoc
abstract mixin class _$FoodIngredientCopyWith<$Res> implements $FoodIngredientCopyWith<$Res> {
  factory _$FoodIngredientCopyWith(_FoodIngredient value, $Res Function(_FoodIngredient) _then) = __$FoodIngredientCopyWithImpl;
@override @useResult
$Res call({
 String id, num qty
});




}
/// @nodoc
class __$FoodIngredientCopyWithImpl<$Res>
    implements _$FoodIngredientCopyWith<$Res> {
  __$FoodIngredientCopyWithImpl(this._self, this._then);

  final _FoodIngredient _self;
  final $Res Function(_FoodIngredient) _then;

/// Create a copy of FoodIngredient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? qty = null,}) {
  return _then(_FoodIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$Recipe {

 String get id; String get name; String get foodId; int? get timeMin; List<String> get steps; String? get batchCook; String? get quickVersion; String? get youtubeSearch; String? get note;
/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeCopyWith<Recipe> get copyWith => _$RecipeCopyWithImpl<Recipe>(this as Recipe, _$identity);

  /// Serializes this Recipe to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recipe;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recipe&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.timeMin, _this.timeMin) || other.timeMin == _this.timeMin)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&(identical(other.batchCook, _this.batchCook) || other.batchCook == _this.batchCook)&&(identical(other.quickVersion, _this.quickVersion) || other.quickVersion == _this.quickVersion)&&(identical(other.youtubeSearch, _this.youtubeSearch) || other.youtubeSearch == _this.youtubeSearch)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recipe;
  return Object.hash(runtimeType,_this.id,_this.name,_this.foodId,_this.timeMin,const DeepCollectionEquality().hash(_this.steps),_this.batchCook,_this.quickVersion,_this.youtubeSearch,_this.note);
}

@override
String toString() {
  final _this = this as Recipe;
  return 'Recipe(id: ${_this.id}, name: ${_this.name}, foodId: ${_this.foodId}, timeMin: ${_this.timeMin}, steps: ${_this.steps}, batchCook: ${_this.batchCook}, quickVersion: ${_this.quickVersion}, youtubeSearch: ${_this.youtubeSearch}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $RecipeCopyWith<$Res>  {
  factory $RecipeCopyWith(Recipe value, $Res Function(Recipe) _then) = _$RecipeCopyWithImpl;
@useResult
$Res call({
 String id, String name, String foodId, int? timeMin, List<String> steps, String? batchCook, String? quickVersion, String? youtubeSearch, String? note
});




}
/// @nodoc
class _$RecipeCopyWithImpl<$Res>
    implements $RecipeCopyWith<$Res> {
  _$RecipeCopyWithImpl(this._self, this._then);

  final Recipe _self;
  final $Res Function(Recipe) _then;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? foodId = null,Object? timeMin = freezed,Object? steps = null,Object? batchCook = freezed,Object? quickVersion = freezed,Object? youtubeSearch = freezed,Object? note = freezed,}) {
  return _then(Recipe(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,timeMin: freezed == timeMin ? _self.timeMin : timeMin // ignore: cast_nullable_to_non_nullable
as int?,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<String>,batchCook: freezed == batchCook ? _self.batchCook : batchCook // ignore: cast_nullable_to_non_nullable
as String?,quickVersion: freezed == quickVersion ? _self.quickVersion : quickVersion // ignore: cast_nullable_to_non_nullable
as String?,youtubeSearch: freezed == youtubeSearch ? _self.youtubeSearch : youtubeSearch // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Recipe].
extension RecipePatterns on Recipe {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recipe value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recipe() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recipe value)  $default,){
final _that = this;
switch (_that) {
case _Recipe():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recipe value)?  $default,){
final _that = this;
switch (_that) {
case _Recipe() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String foodId,  int? timeMin,  List<String> steps,  String? batchCook,  String? quickVersion,  String? youtubeSearch,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recipe() when $default != null:
return $default(_that.id,_that.name,_that.foodId,_that.timeMin,_that.steps,_that.batchCook,_that.quickVersion,_that.youtubeSearch,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String foodId,  int? timeMin,  List<String> steps,  String? batchCook,  String? quickVersion,  String? youtubeSearch,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Recipe():
return $default(_that.id,_that.name,_that.foodId,_that.timeMin,_that.steps,_that.batchCook,_that.quickVersion,_that.youtubeSearch,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String foodId,  int? timeMin,  List<String> steps,  String? batchCook,  String? quickVersion,  String? youtubeSearch,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Recipe() when $default != null:
return $default(_that.id,_that.name,_that.foodId,_that.timeMin,_that.steps,_that.batchCook,_that.quickVersion,_that.youtubeSearch,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recipe implements Recipe {
  const _Recipe({required this.id, required this.name, required this.foodId, this.timeMin, required  List<String> steps, this.batchCook, this.quickVersion, this.youtubeSearch, this.note}): _steps = steps;
  factory _Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);

@override final  String id;
@override final  String name;
@override final  String foodId;
@override final  int? timeMin;
 final  List<String> _steps;
@override List<String> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

@override final  String? batchCook;
@override final  String? quickVersion;
@override final  String? youtubeSearch;
@override final  String? note;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeCopyWith<_Recipe> get copyWith => __$RecipeCopyWithImpl<_Recipe>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recipe&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.timeMin, timeMin) || other.timeMin == timeMin)&&const DeepCollectionEquality().equals(other.steps, _steps)&&(identical(other.batchCook, batchCook) || other.batchCook == batchCook)&&(identical(other.quickVersion, quickVersion) || other.quickVersion == quickVersion)&&(identical(other.youtubeSearch, youtubeSearch) || other.youtubeSearch == youtubeSearch)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,foodId,timeMin,const DeepCollectionEquality().hash(_steps),batchCook,quickVersion,youtubeSearch,note);
}

@override
String toString() {
    return 'Recipe(id: $id, name: $name, foodId: $foodId, timeMin: $timeMin, steps: $steps, batchCook: $batchCook, quickVersion: $quickVersion, youtubeSearch: $youtubeSearch, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RecipeCopyWith<$Res> implements $RecipeCopyWith<$Res> {
  factory _$RecipeCopyWith(_Recipe value, $Res Function(_Recipe) _then) = __$RecipeCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String foodId, int? timeMin, List<String> steps, String? batchCook, String? quickVersion, String? youtubeSearch, String? note
});




}
/// @nodoc
class __$RecipeCopyWithImpl<$Res>
    implements _$RecipeCopyWith<$Res> {
  __$RecipeCopyWithImpl(this._self, this._then);

  final _Recipe _self;
  final $Res Function(_Recipe) _then;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? foodId = null,Object? timeMin = freezed,Object? steps = null,Object? batchCook = freezed,Object? quickVersion = freezed,Object? youtubeSearch = freezed,Object? note = freezed,}) {
  return _then(_Recipe(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,timeMin: freezed == timeMin ? _self.timeMin : timeMin // ignore: cast_nullable_to_non_nullable
as int?,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<String>,batchCook: freezed == batchCook ? _self.batchCook : batchCook // ignore: cast_nullable_to_non_nullable
as String?,quickVersion: freezed == quickVersion ? _self.quickVersion : quickVersion // ignore: cast_nullable_to_non_nullable
as String?,youtubeSearch: freezed == youtubeSearch ? _self.youtubeSearch : youtubeSearch // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
