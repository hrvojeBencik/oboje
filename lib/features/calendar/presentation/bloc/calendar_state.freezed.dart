// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calendar_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CalendarState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CalendarState()';
}


}

/// @nodoc
class $CalendarStateCopyWith<$Res>  {
$CalendarStateCopyWith(CalendarState _, $Res Function(CalendarState) __);
}


/// Adds pattern-matching-related methods to [CalendarState].
extension CalendarStatePatterns on CalendarState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CalendarLoading value)?  loading,TResult Function( CalendarLoaded value)?  loaded,TResult Function( CalendarError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CalendarLoading() when loading != null:
return loading(_that);case CalendarLoaded() when loaded != null:
return loaded(_that);case CalendarError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CalendarLoading value)  loading,required TResult Function( CalendarLoaded value)  loaded,required TResult Function( CalendarError value)  error,}){
final _that = this;
switch (_that) {
case CalendarLoading():
return loading(_that);case CalendarLoaded():
return loaded(_that);case CalendarError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CalendarLoading value)?  loading,TResult? Function( CalendarLoaded value)?  loaded,TResult? Function( CalendarError value)?  error,}){
final _that = this;
switch (_that) {
case CalendarLoading() when loading != null:
return loading(_that);case CalendarLoaded() when loaded != null:
return loaded(_that);case CalendarError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<AgendaGroup> groups,  Set<String> pinnedIds,  Event? pendingDelete,  bool showEarlier,  List<Event> earlierEvents,  DateTime today,  List<Event> events,  DateTime selectedDay,  bool dayFiltered,  bool monthView,  List<Event> dayEvents,  List<DeviceEvent> deviceEvents,  Map<String, DeviceEvent> deviceById)?  loaded,TResult Function()?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CalendarLoading() when loading != null:
return loading();case CalendarLoaded() when loaded != null:
return loaded(_that.groups,_that.pinnedIds,_that.pendingDelete,_that.showEarlier,_that.earlierEvents,_that.today,_that.events,_that.selectedDay,_that.dayFiltered,_that.monthView,_that.dayEvents,_that.deviceEvents,_that.deviceById);case CalendarError() when error != null:
return error();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<AgendaGroup> groups,  Set<String> pinnedIds,  Event? pendingDelete,  bool showEarlier,  List<Event> earlierEvents,  DateTime today,  List<Event> events,  DateTime selectedDay,  bool dayFiltered,  bool monthView,  List<Event> dayEvents,  List<DeviceEvent> deviceEvents,  Map<String, DeviceEvent> deviceById)  loaded,required TResult Function()  error,}) {final _that = this;
switch (_that) {
case CalendarLoading():
return loading();case CalendarLoaded():
return loaded(_that.groups,_that.pinnedIds,_that.pendingDelete,_that.showEarlier,_that.earlierEvents,_that.today,_that.events,_that.selectedDay,_that.dayFiltered,_that.monthView,_that.dayEvents,_that.deviceEvents,_that.deviceById);case CalendarError():
return error();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<AgendaGroup> groups,  Set<String> pinnedIds,  Event? pendingDelete,  bool showEarlier,  List<Event> earlierEvents,  DateTime today,  List<Event> events,  DateTime selectedDay,  bool dayFiltered,  bool monthView,  List<Event> dayEvents,  List<DeviceEvent> deviceEvents,  Map<String, DeviceEvent> deviceById)?  loaded,TResult? Function()?  error,}) {final _that = this;
switch (_that) {
case CalendarLoading() when loading != null:
return loading();case CalendarLoaded() when loaded != null:
return loaded(_that.groups,_that.pinnedIds,_that.pendingDelete,_that.showEarlier,_that.earlierEvents,_that.today,_that.events,_that.selectedDay,_that.dayFiltered,_that.monthView,_that.dayEvents,_that.deviceEvents,_that.deviceById);case CalendarError() when error != null:
return error();case _:
  return null;

}
}

}

/// @nodoc


class CalendarLoading implements CalendarState {
  const CalendarLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CalendarState.loading()';
}


}




/// @nodoc


class CalendarLoaded implements CalendarState {
  const CalendarLoaded({required  List<AgendaGroup> groups, required  Set<String> pinnedIds, this.pendingDelete, this.showEarlier = false,  List<Event> earlierEvents = const <Event>[], required this.today,  List<Event> events = const <Event>[], required this.selectedDay, this.dayFiltered = false, this.monthView = false,  List<Event> dayEvents = const <Event>[],  List<DeviceEvent> deviceEvents = const <DeviceEvent>[],  Map<String, DeviceEvent> deviceById = const <String, DeviceEvent>{}}): _groups = groups,_pinnedIds = pinnedIds,_earlierEvents = earlierEvents,_events = events,_dayEvents = dayEvents,_deviceEvents = deviceEvents,_deviceById = deviceById;
  

 final  List<AgendaGroup> _groups;
 List<AgendaGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  Set<String> _pinnedIds;
 Set<String> get pinnedIds {
  if (_pinnedIds is EqualUnmodifiableSetView) return _pinnedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pinnedIds);
}

 final  Event? pendingDelete;
@JsonKey() final  bool showEarlier;
 final  List<Event> _earlierEvents;
@JsonKey() List<Event> get earlierEvents {
  if (_earlierEvents is EqualUnmodifiableListView) return _earlierEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_earlierEvents);
}

 final  DateTime today;
 final  List<Event> _events;
@JsonKey() List<Event> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

 final  DateTime selectedDay;
@JsonKey() final  bool dayFiltered;
@JsonKey() final  bool monthView;
 final  List<Event> _dayEvents;
@JsonKey() List<Event> get dayEvents {
  if (_dayEvents is EqualUnmodifiableListView) return _dayEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayEvents);
}

 final  List<DeviceEvent> _deviceEvents;
@JsonKey() List<DeviceEvent> get deviceEvents {
  if (_deviceEvents is EqualUnmodifiableListView) return _deviceEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deviceEvents);
}

 final  Map<String, DeviceEvent> _deviceById;
@JsonKey() Map<String, DeviceEvent> get deviceById {
  if (_deviceById is EqualUnmodifiableMapView) return _deviceById;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_deviceById);
}


/// Create a copy of CalendarState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarLoadedCopyWith<CalendarLoaded> get copyWith => _$CalendarLoadedCopyWithImpl<CalendarLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarLoaded&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.pinnedIds, _pinnedIds)&&(identical(other.pendingDelete, pendingDelete) || other.pendingDelete == pendingDelete)&&(identical(other.showEarlier, showEarlier) || other.showEarlier == showEarlier)&&const DeepCollectionEquality().equals(other.earlierEvents, _earlierEvents)&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.dayFiltered, dayFiltered) || other.dayFiltered == dayFiltered)&&(identical(other.monthView, monthView) || other.monthView == monthView)&&const DeepCollectionEquality().equals(other.dayEvents, _dayEvents)&&const DeepCollectionEquality().equals(other.deviceEvents, _deviceEvents)&&const DeepCollectionEquality().equals(other.deviceById, _deviceById));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_pinnedIds),pendingDelete,showEarlier,const DeepCollectionEquality().hash(_earlierEvents),today,const DeepCollectionEquality().hash(_events),selectedDay,dayFiltered,monthView,const DeepCollectionEquality().hash(_dayEvents),const DeepCollectionEquality().hash(_deviceEvents),const DeepCollectionEquality().hash(_deviceById));
}

@override
String toString() {
    return 'CalendarState.loaded(groups: $groups, pinnedIds: $pinnedIds, pendingDelete: $pendingDelete, showEarlier: $showEarlier, earlierEvents: $earlierEvents, today: $today, events: $events, selectedDay: $selectedDay, dayFiltered: $dayFiltered, monthView: $monthView, dayEvents: $dayEvents, deviceEvents: $deviceEvents, deviceById: $deviceById)';
}


}

/// @nodoc
abstract mixin class $CalendarLoadedCopyWith<$Res> implements $CalendarStateCopyWith<$Res> {
  factory $CalendarLoadedCopyWith(CalendarLoaded value, $Res Function(CalendarLoaded) _then) = _$CalendarLoadedCopyWithImpl;
@useResult
$Res call({
 List<AgendaGroup> groups, Set<String> pinnedIds, Event? pendingDelete, bool showEarlier, List<Event> earlierEvents, DateTime today, List<Event> events, DateTime selectedDay, bool dayFiltered, bool monthView, List<Event> dayEvents, List<DeviceEvent> deviceEvents, Map<String, DeviceEvent> deviceById
});


$EventCopyWith<$Res>? get pendingDelete;

}
/// @nodoc
class _$CalendarLoadedCopyWithImpl<$Res>
    implements $CalendarLoadedCopyWith<$Res> {
  _$CalendarLoadedCopyWithImpl(this._self, this._then);

  final CalendarLoaded _self;
  final $Res Function(CalendarLoaded) _then;

/// Create a copy of CalendarState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? groups = null,Object? pinnedIds = null,Object? pendingDelete = freezed,Object? showEarlier = null,Object? earlierEvents = null,Object? today = null,Object? events = null,Object? selectedDay = null,Object? dayFiltered = null,Object? monthView = null,Object? dayEvents = null,Object? deviceEvents = null,Object? deviceById = null,}) {
  return _then(CalendarLoaded(
groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<AgendaGroup>,pinnedIds: null == pinnedIds ? _self._pinnedIds : pinnedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingDelete: freezed == pendingDelete ? _self.pendingDelete : pendingDelete // ignore: cast_nullable_to_non_nullable
as Event?,showEarlier: null == showEarlier ? _self.showEarlier : showEarlier // ignore: cast_nullable_to_non_nullable
as bool,earlierEvents: null == earlierEvents ? _self._earlierEvents : earlierEvents // ignore: cast_nullable_to_non_nullable
as List<Event>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<Event>,selectedDay: null == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime,dayFiltered: null == dayFiltered ? _self.dayFiltered : dayFiltered // ignore: cast_nullable_to_non_nullable
as bool,monthView: null == monthView ? _self.monthView : monthView // ignore: cast_nullable_to_non_nullable
as bool,dayEvents: null == dayEvents ? _self._dayEvents : dayEvents // ignore: cast_nullable_to_non_nullable
as List<Event>,deviceEvents: null == deviceEvents ? _self._deviceEvents : deviceEvents // ignore: cast_nullable_to_non_nullable
as List<DeviceEvent>,deviceById: null == deviceById ? _self._deviceById : deviceById // ignore: cast_nullable_to_non_nullable
as Map<String, DeviceEvent>,
  ));
}

/// Create a copy of CalendarState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventCopyWith<$Res>? get pendingDelete {
    if (_self.pendingDelete == null) {
    return null;
  }

  return $EventCopyWith<$Res>(_self.pendingDelete!, (value) {
    return _then(_self.copyWith(pendingDelete: value));
  });
}
}

/// @nodoc


class CalendarError implements CalendarState {
  const CalendarError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CalendarState.error()';
}


}




// dart format on
