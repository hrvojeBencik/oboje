// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_event_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddEventState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddEventState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AddEventState()';
}


}

/// @nodoc
class $AddEventStateCopyWith<$Res>  {
$AddEventStateCopyWith(AddEventState _, $Res Function(AddEventState) __);
}


/// Adds pattern-matching-related methods to [AddEventState].
extension AddEventStatePatterns on AddEventState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AddEventEditing value)?  editing,TResult Function( AddEventSaved value)?  saved,TResult Function( AddEventFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AddEventEditing() when editing != null:
return editing(_that);case AddEventSaved() when saved != null:
return saved(_that);case AddEventFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AddEventEditing value)  editing,required TResult Function( AddEventSaved value)  saved,required TResult Function( AddEventFailure value)  failure,}){
final _that = this;
switch (_that) {
case AddEventEditing():
return editing(_that);case AddEventSaved():
return saved(_that);case AddEventFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AddEventEditing value)?  editing,TResult? Function( AddEventSaved value)?  saved,TResult? Function( AddEventFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AddEventEditing() when editing != null:
return editing(_that);case AddEventSaved() when saved != null:
return saved(_that);case AddEventFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String title,  DateTime startsAt,  DateTime? endsAt,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool allDay,  String location,  ReminderOption reminder,  bool isPinned,  bool isPersonal,  bool submitting)?  editing,TResult Function( Event event)?  saved,TResult Function( String code)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AddEventEditing() when editing != null:
return editing(_that.title,_that.startsAt,_that.endsAt,_that.repeatRule,_that.repeatUntil,_that.allDay,_that.location,_that.reminder,_that.isPinned,_that.isPersonal,_that.submitting);case AddEventSaved() when saved != null:
return saved(_that.event);case AddEventFailure() when failure != null:
return failure(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String title,  DateTime startsAt,  DateTime? endsAt,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool allDay,  String location,  ReminderOption reminder,  bool isPinned,  bool isPersonal,  bool submitting)  editing,required TResult Function( Event event)  saved,required TResult Function( String code)  failure,}) {final _that = this;
switch (_that) {
case AddEventEditing():
return editing(_that.title,_that.startsAt,_that.endsAt,_that.repeatRule,_that.repeatUntil,_that.allDay,_that.location,_that.reminder,_that.isPinned,_that.isPersonal,_that.submitting);case AddEventSaved():
return saved(_that.event);case AddEventFailure():
return failure(_that.code);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String title,  DateTime startsAt,  DateTime? endsAt,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool allDay,  String location,  ReminderOption reminder,  bool isPinned,  bool isPersonal,  bool submitting)?  editing,TResult? Function( Event event)?  saved,TResult? Function( String code)?  failure,}) {final _that = this;
switch (_that) {
case AddEventEditing() when editing != null:
return editing(_that.title,_that.startsAt,_that.endsAt,_that.repeatRule,_that.repeatUntil,_that.allDay,_that.location,_that.reminder,_that.isPinned,_that.isPersonal,_that.submitting);case AddEventSaved() when saved != null:
return saved(_that.event);case AddEventFailure() when failure != null:
return failure(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class AddEventEditing implements AddEventState {
  const AddEventEditing({required this.title, required this.startsAt, this.endsAt, this.repeatRule = RepeatRule.never, this.repeatUntil, this.allDay = false, this.location = '', this.reminder = ReminderOption.none, this.isPinned = false, this.isPersonal = false, this.submitting = false});
  

 final  String title;
 final  DateTime startsAt;
/// `null` when the event has no end. For an all-day event this is the
/// last covered day (date-only, inclusive).
 final  DateTime? endsAt;
@JsonKey() final  RepeatRule repeatRule;
/// Date-only; `null` repeats forever. Only set when [repeatRule] repeats.
 final  DateTime? repeatUntil;
@JsonKey() final  bool allDay;
@JsonKey() final  String location;
@JsonKey() final  ReminderOption reminder;
@JsonKey() final  bool isPinned;
/// "Just me": visible to the partner, but only the creator can change it.
@JsonKey() final  bool isPersonal;
@JsonKey() final  bool submitting;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddEventEditingCopyWith<AddEventEditing> get copyWith => _$AddEventEditingCopyWithImpl<AddEventEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddEventEditing&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.repeatRule, repeatRule) || other.repeatRule == repeatRule)&&(identical(other.repeatUntil, repeatUntil) || other.repeatUntil == repeatUntil)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.location, location) || other.location == location)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isPersonal, isPersonal) || other.isPersonal == isPersonal)&&(identical(other.submitting, submitting) || other.submitting == submitting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,startsAt,endsAt,repeatRule,repeatUntil,allDay,location,reminder,isPinned,isPersonal,submitting);
}

@override
String toString() {
    return 'AddEventState.editing(title: $title, startsAt: $startsAt, endsAt: $endsAt, repeatRule: $repeatRule, repeatUntil: $repeatUntil, allDay: $allDay, location: $location, reminder: $reminder, isPinned: $isPinned, isPersonal: $isPersonal, submitting: $submitting)';
}


}

/// @nodoc
abstract mixin class $AddEventEditingCopyWith<$Res> implements $AddEventStateCopyWith<$Res> {
  factory $AddEventEditingCopyWith(AddEventEditing value, $Res Function(AddEventEditing) _then) = _$AddEventEditingCopyWithImpl;
@useResult
$Res call({
 String title, DateTime startsAt, DateTime? endsAt, RepeatRule repeatRule, DateTime? repeatUntil, bool allDay, String location, ReminderOption reminder, bool isPinned, bool isPersonal, bool submitting
});




}
/// @nodoc
class _$AddEventEditingCopyWithImpl<$Res>
    implements $AddEventEditingCopyWith<$Res> {
  _$AddEventEditingCopyWithImpl(this._self, this._then);

  final AddEventEditing _self;
  final $Res Function(AddEventEditing) _then;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? repeatRule = null,Object? repeatUntil = freezed,Object? allDay = null,Object? location = null,Object? reminder = null,Object? isPinned = null,Object? isPersonal = null,Object? submitting = null,}) {
  return _then(AddEventEditing(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,repeatRule: null == repeatRule ? _self.repeatRule : repeatRule // ignore: cast_nullable_to_non_nullable
as RepeatRule,repeatUntil: freezed == repeatUntil ? _self.repeatUntil : repeatUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as ReminderOption,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isPersonal: null == isPersonal ? _self.isPersonal : isPersonal // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AddEventSaved implements AddEventState {
  const AddEventSaved(this.event);
  

 final  Event event;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddEventSavedCopyWith<AddEventSaved> get copyWith => _$AddEventSavedCopyWithImpl<AddEventSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddEventSaved&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event);
}

@override
String toString() {
    return 'AddEventState.saved(event: $event)';
}


}

/// @nodoc
abstract mixin class $AddEventSavedCopyWith<$Res> implements $AddEventStateCopyWith<$Res> {
  factory $AddEventSavedCopyWith(AddEventSaved value, $Res Function(AddEventSaved) _then) = _$AddEventSavedCopyWithImpl;
@useResult
$Res call({
 Event event
});


$EventCopyWith<$Res> get event;

}
/// @nodoc
class _$AddEventSavedCopyWithImpl<$Res>
    implements $AddEventSavedCopyWith<$Res> {
  _$AddEventSavedCopyWithImpl(this._self, this._then);

  final AddEventSaved _self;
  final $Res Function(AddEventSaved) _then;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,}) {
  return _then(AddEventSaved(
null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as Event,
  ));
}

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventCopyWith<$Res> get event {
  
  return $EventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}

/// @nodoc


class AddEventFailure implements AddEventState {
  const AddEventFailure(this.code);
  

 final  String code;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddEventFailureCopyWith<AddEventFailure> get copyWith => _$AddEventFailureCopyWithImpl<AddEventFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddEventFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'AddEventState.failure(code: $code)';
}


}

/// @nodoc
abstract mixin class $AddEventFailureCopyWith<$Res> implements $AddEventStateCopyWith<$Res> {
  factory $AddEventFailureCopyWith(AddEventFailure value, $Res Function(AddEventFailure) _then) = _$AddEventFailureCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$AddEventFailureCopyWithImpl<$Res>
    implements $AddEventFailureCopyWith<$Res> {
  _$AddEventFailureCopyWithImpl(this._self, this._then);

  final AddEventFailure _self;
  final $Res Function(AddEventFailure) _then;

/// Create a copy of AddEventState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AddEventFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
