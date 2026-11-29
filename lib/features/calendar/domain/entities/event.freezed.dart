// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Event {

 String get id; String get title; DateTime get startsAt; DateTime? get endsAt; bool get allDay; String? get location; String? get category; int? get reminderMinutes; RepeatRule get repeatRule; DateTime? get repeatUntil; bool get isPinned; bool get isPersonal; String get createdBy; DateTime get updatedAt;
/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCopyWith<Event> get copyWith => _$EventCopyWithImpl<Event>(this as Event, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Event;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Event&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.allDay, _this.allDay) || other.allDay == _this.allDay)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.reminderMinutes, _this.reminderMinutes) || other.reminderMinutes == _this.reminderMinutes)&&(identical(other.repeatRule, _this.repeatRule) || other.repeatRule == _this.repeatRule)&&(identical(other.repeatUntil, _this.repeatUntil) || other.repeatUntil == _this.repeatUntil)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&(identical(other.isPersonal, _this.isPersonal) || other.isPersonal == _this.isPersonal)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Event;
  return Object.hash(runtimeType,_this.id,_this.title,_this.startsAt,_this.endsAt,_this.allDay,_this.location,_this.category,_this.reminderMinutes,_this.repeatRule,_this.repeatUntil,_this.isPinned,_this.isPersonal,_this.createdBy,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Event;
  return 'Event(id: ${_this.id}, title: ${_this.title}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, allDay: ${_this.allDay}, location: ${_this.location}, category: ${_this.category}, reminderMinutes: ${_this.reminderMinutes}, repeatRule: ${_this.repeatRule}, repeatUntil: ${_this.repeatUntil}, isPinned: ${_this.isPinned}, isPersonal: ${_this.isPersonal}, createdBy: ${_this.createdBy}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $EventCopyWith<$Res>  {
  factory $EventCopyWith(Event value, $Res Function(Event) _then) = _$EventCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime startsAt, DateTime? endsAt, bool allDay, String? location, String? category, int? reminderMinutes, RepeatRule repeatRule, DateTime? repeatUntil, bool isPinned, bool isPersonal, String createdBy, DateTime updatedAt
});




}
/// @nodoc
class _$EventCopyWithImpl<$Res>
    implements $EventCopyWith<$Res> {
  _$EventCopyWithImpl(this._self, this._then);

  final Event _self;
  final $Res Function(Event) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? allDay = null,Object? location = freezed,Object? category = freezed,Object? reminderMinutes = freezed,Object? repeatRule = null,Object? repeatUntil = freezed,Object? isPinned = null,Object? isPersonal = null,Object? createdBy = null,Object? updatedAt = null,}) {
  return _then(Event(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,reminderMinutes: freezed == reminderMinutes ? _self.reminderMinutes : reminderMinutes // ignore: cast_nullable_to_non_nullable
as int?,repeatRule: null == repeatRule ? _self.repeatRule : repeatRule // ignore: cast_nullable_to_non_nullable
as RepeatRule,repeatUntil: freezed == repeatUntil ? _self.repeatUntil : repeatUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isPersonal: null == isPersonal ? _self.isPersonal : isPersonal // ignore: cast_nullable_to_non_nullable
as bool,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Event].
extension EventPatterns on Event {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Event value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Event() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Event value)  $default,){
final _that = this;
switch (_that) {
case _Event():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Event value)?  $default,){
final _that = this;
switch (_that) {
case _Event() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  bool allDay,  String? location,  String? category,  int? reminderMinutes,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool isPinned,  bool isPersonal,  String createdBy,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Event() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.location,_that.category,_that.reminderMinutes,_that.repeatRule,_that.repeatUntil,_that.isPinned,_that.isPersonal,_that.createdBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  bool allDay,  String? location,  String? category,  int? reminderMinutes,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool isPinned,  bool isPersonal,  String createdBy,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Event():
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.location,_that.category,_that.reminderMinutes,_that.repeatRule,_that.repeatUntil,_that.isPinned,_that.isPersonal,_that.createdBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  bool allDay,  String? location,  String? category,  int? reminderMinutes,  RepeatRule repeatRule,  DateTime? repeatUntil,  bool isPinned,  bool isPersonal,  String createdBy,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Event() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.allDay,_that.location,_that.category,_that.reminderMinutes,_that.repeatRule,_that.repeatUntil,_that.isPinned,_that.isPersonal,_that.createdBy,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Event implements Event {
  const _Event({required this.id, required this.title, required this.startsAt, this.endsAt, this.allDay = false, this.location, this.category, this.reminderMinutes, this.repeatRule = RepeatRule.never, this.repeatUntil, this.isPinned = false, this.isPersonal = false, required this.createdBy, required this.updatedAt});
  

@override final  String id;
@override final  String title;
@override final  DateTime startsAt;
@override final  DateTime? endsAt;
@override@JsonKey() final  bool allDay;
@override final  String? location;
@override final  String? category;
@override final  int? reminderMinutes;
@override@JsonKey() final  RepeatRule repeatRule;
@override final  DateTime? repeatUntil;
@override@JsonKey() final  bool isPinned;
@override@JsonKey() final  bool isPersonal;
@override final  String createdBy;
@override final  DateTime updatedAt;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCopyWith<_Event> get copyWith => __$EventCopyWithImpl<_Event>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Event&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.location, location) || other.location == location)&&(identical(other.category, category) || other.category == category)&&(identical(other.reminderMinutes, reminderMinutes) || other.reminderMinutes == reminderMinutes)&&(identical(other.repeatRule, repeatRule) || other.repeatRule == repeatRule)&&(identical(other.repeatUntil, repeatUntil) || other.repeatUntil == repeatUntil)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isPersonal, isPersonal) || other.isPersonal == isPersonal)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,startsAt,endsAt,allDay,location,category,reminderMinutes,repeatRule,repeatUntil,isPinned,isPersonal,createdBy,updatedAt);
}

@override
String toString() {
    return 'Event(id: $id, title: $title, startsAt: $startsAt, endsAt: $endsAt, allDay: $allDay, location: $location, category: $category, reminderMinutes: $reminderMinutes, repeatRule: $repeatRule, repeatUntil: $repeatUntil, isPinned: $isPinned, isPersonal: $isPersonal, createdBy: $createdBy, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$EventCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory _$EventCopyWith(_Event value, $Res Function(_Event) _then) = __$EventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime startsAt, DateTime? endsAt, bool allDay, String? location, String? category, int? reminderMinutes, RepeatRule repeatRule, DateTime? repeatUntil, bool isPinned, bool isPersonal, String createdBy, DateTime updatedAt
});




}
/// @nodoc
class __$EventCopyWithImpl<$Res>
    implements _$EventCopyWith<$Res> {
  __$EventCopyWithImpl(this._self, this._then);

  final _Event _self;
  final $Res Function(_Event) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? allDay = null,Object? location = freezed,Object? category = freezed,Object? reminderMinutes = freezed,Object? repeatRule = null,Object? repeatUntil = freezed,Object? isPinned = null,Object? isPersonal = null,Object? createdBy = null,Object? updatedAt = null,}) {
  return _then(_Event(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,reminderMinutes: freezed == reminderMinutes ? _self.reminderMinutes : reminderMinutes // ignore: cast_nullable_to_non_nullable
as int?,repeatRule: null == repeatRule ? _self.repeatRule : repeatRule // ignore: cast_nullable_to_non_nullable
as RepeatRule,repeatUntil: freezed == repeatUntil ? _self.repeatUntil : repeatUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isPersonal: null == isPersonal ? _self.isPersonal : isPersonal // ignore: cast_nullable_to_non_nullable
as bool,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
