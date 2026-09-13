// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventDetailState()';
}


}

/// @nodoc
class $EventDetailStateCopyWith<$Res>  {
$EventDetailStateCopyWith(EventDetailState _, $Res Function(EventDetailState) __);
}


/// Adds pattern-matching-related methods to [EventDetailState].
extension EventDetailStatePatterns on EventDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EventDetailLoading value)?  loading,TResult Function( EventDetailLoaded value)?  loaded,TResult Function( EventDetailMissing value)?  missing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case EventDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EventDetailLoading value)  loading,required TResult Function( EventDetailLoaded value)  loaded,required TResult Function( EventDetailMissing value)  missing,}){
final _that = this;
switch (_that) {
case EventDetailLoading():
return loading(_that);case EventDetailLoaded():
return loaded(_that);case EventDetailMissing():
return missing(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EventDetailLoading value)?  loading,TResult? Function( EventDetailLoaded value)?  loaded,TResult? Function( EventDetailMissing value)?  missing,}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case EventDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Event event,  DateTime now)?  loaded,TResult Function()?  missing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.now);case EventDetailMissing() when missing != null:
return missing();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Event event,  DateTime now)  loaded,required TResult Function()  missing,}) {final _that = this;
switch (_that) {
case EventDetailLoading():
return loading();case EventDetailLoaded():
return loaded(_that.event,_that.now);case EventDetailMissing():
return missing();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Event event,  DateTime now)?  loaded,TResult? Function()?  missing,}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.now);case EventDetailMissing() when missing != null:
return missing();case _:
  return null;

}
}

}

/// @nodoc


class EventDetailLoading implements EventDetailState {
  const EventDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventDetailState.loading()';
}


}




/// @nodoc


class EventDetailLoaded implements EventDetailState {
  const EventDetailLoaded(this.event, {required this.now});
  

 final  Event event;
 final  DateTime now;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDetailLoadedCopyWith<EventDetailLoaded> get copyWith => _$EventDetailLoadedCopyWithImpl<EventDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailLoaded&&(identical(other.event, event) || other.event == event)&&(identical(other.now, now) || other.now == now));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event,now);
}

@override
String toString() {
    return 'EventDetailState.loaded(event: $event, now: $now)';
}


}

/// @nodoc
abstract mixin class $EventDetailLoadedCopyWith<$Res> implements $EventDetailStateCopyWith<$Res> {
  factory $EventDetailLoadedCopyWith(EventDetailLoaded value, $Res Function(EventDetailLoaded) _then) = _$EventDetailLoadedCopyWithImpl;
@useResult
$Res call({
 Event event, DateTime now
});


$EventCopyWith<$Res> get event;

}
/// @nodoc
class _$EventDetailLoadedCopyWithImpl<$Res>
    implements $EventDetailLoadedCopyWith<$Res> {
  _$EventDetailLoadedCopyWithImpl(this._self, this._then);

  final EventDetailLoaded _self;
  final $Res Function(EventDetailLoaded) _then;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,Object? now = null,}) {
  return _then(EventDetailLoaded(
null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as Event,now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of EventDetailState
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


class EventDetailMissing implements EventDetailState {
  const EventDetailMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventDetailState.missing()';
}


}




// dart format on
