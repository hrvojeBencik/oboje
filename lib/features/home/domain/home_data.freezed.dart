// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeData {

 String get partnerName; String get partnerInitial; String get myName; String get myInitial; DateTime? get partnerLastActive; Event? get countdown; List<ShoppingList> get activeLists; MonthSummary get monthSpend; List<Event> get upcoming; String get currency; List<PartnerActivity> get activity;
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataCopyWith<HomeData> get copyWith => _$HomeDataCopyWithImpl<HomeData>(this as HomeData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeData&&(identical(other.partnerName, _this.partnerName) || other.partnerName == _this.partnerName)&&(identical(other.partnerInitial, _this.partnerInitial) || other.partnerInitial == _this.partnerInitial)&&(identical(other.myName, _this.myName) || other.myName == _this.myName)&&(identical(other.myInitial, _this.myInitial) || other.myInitial == _this.myInitial)&&(identical(other.partnerLastActive, _this.partnerLastActive) || other.partnerLastActive == _this.partnerLastActive)&&(identical(other.countdown, _this.countdown) || other.countdown == _this.countdown)&&const DeepCollectionEquality().equals(other.activeLists, _this.activeLists)&&(identical(other.monthSpend, _this.monthSpend) || other.monthSpend == _this.monthSpend)&&const DeepCollectionEquality().equals(other.upcoming, _this.upcoming)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.activity, _this.activity));
}


@override
int get hashCode {
  final _this = this as HomeData;
  return Object.hash(runtimeType,_this.partnerName,_this.partnerInitial,_this.myName,_this.myInitial,_this.partnerLastActive,_this.countdown,const DeepCollectionEquality().hash(_this.activeLists),_this.monthSpend,const DeepCollectionEquality().hash(_this.upcoming),_this.currency,const DeepCollectionEquality().hash(_this.activity));
}

@override
String toString() {
  final _this = this as HomeData;
  return 'HomeData(partnerName: ${_this.partnerName}, partnerInitial: ${_this.partnerInitial}, myName: ${_this.myName}, myInitial: ${_this.myInitial}, partnerLastActive: ${_this.partnerLastActive}, countdown: ${_this.countdown}, activeLists: ${_this.activeLists}, monthSpend: ${_this.monthSpend}, upcoming: ${_this.upcoming}, currency: ${_this.currency}, activity: ${_this.activity})';
}


}

/// @nodoc
abstract mixin class $HomeDataCopyWith<$Res>  {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) _then) = _$HomeDataCopyWithImpl;
@useResult
$Res call({
 String partnerName, String partnerInitial, String myName, String myInitial, DateTime? partnerLastActive, Event? countdown, List<ShoppingList> activeLists, MonthSummary monthSpend, List<Event> upcoming, String currency, List<PartnerActivity> activity
});


$EventCopyWith<$Res>? get countdown;$MonthSummaryCopyWith<$Res> get monthSpend;

}
/// @nodoc
class _$HomeDataCopyWithImpl<$Res>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._self, this._then);

  final HomeData _self;
  final $Res Function(HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partnerName = null,Object? partnerInitial = null,Object? myName = null,Object? myInitial = null,Object? partnerLastActive = freezed,Object? countdown = freezed,Object? activeLists = null,Object? monthSpend = null,Object? upcoming = null,Object? currency = null,Object? activity = null,}) {
  return _then(HomeData(
partnerName: null == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String,partnerInitial: null == partnerInitial ? _self.partnerInitial : partnerInitial // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,myInitial: null == myInitial ? _self.myInitial : myInitial // ignore: cast_nullable_to_non_nullable
as String,partnerLastActive: freezed == partnerLastActive ? _self.partnerLastActive : partnerLastActive // ignore: cast_nullable_to_non_nullable
as DateTime?,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Event?,activeLists: null == activeLists ? _self.activeLists : activeLists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,monthSpend: null == monthSpend ? _self.monthSpend : monthSpend // ignore: cast_nullable_to_non_nullable
as MonthSummary,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<Event>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as List<PartnerActivity>,
  ));
}
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventCopyWith<$Res>? get countdown {
    if (_self.countdown == null) {
    return null;
  }

  return $EventCopyWith<$Res>(_self.countdown!, (value) {
    return _then(_self.copyWith(countdown: value));
  });
}/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<$Res> get monthSpend {
  
  return $MonthSummaryCopyWith<$Res>(_self.monthSpend, (value) {
    return _then(_self.copyWith(monthSpend: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeData].
extension HomeDataPatterns on HomeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeData value)  $default,){
final _that = this;
switch (_that) {
case _HomeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeData value)?  $default,){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partnerName,  String partnerInitial,  String myName,  String myInitial,  DateTime? partnerLastActive,  Event? countdown,  List<ShoppingList> activeLists,  MonthSummary monthSpend,  List<Event> upcoming,  String currency,  List<PartnerActivity> activity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.partnerName,_that.partnerInitial,_that.myName,_that.myInitial,_that.partnerLastActive,_that.countdown,_that.activeLists,_that.monthSpend,_that.upcoming,_that.currency,_that.activity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partnerName,  String partnerInitial,  String myName,  String myInitial,  DateTime? partnerLastActive,  Event? countdown,  List<ShoppingList> activeLists,  MonthSummary monthSpend,  List<Event> upcoming,  String currency,  List<PartnerActivity> activity)  $default,) {final _that = this;
switch (_that) {
case _HomeData():
return $default(_that.partnerName,_that.partnerInitial,_that.myName,_that.myInitial,_that.partnerLastActive,_that.countdown,_that.activeLists,_that.monthSpend,_that.upcoming,_that.currency,_that.activity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partnerName,  String partnerInitial,  String myName,  String myInitial,  DateTime? partnerLastActive,  Event? countdown,  List<ShoppingList> activeLists,  MonthSummary monthSpend,  List<Event> upcoming,  String currency,  List<PartnerActivity> activity)?  $default,) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.partnerName,_that.partnerInitial,_that.myName,_that.myInitial,_that.partnerLastActive,_that.countdown,_that.activeLists,_that.monthSpend,_that.upcoming,_that.currency,_that.activity);case _:
  return null;

}
}

}

/// @nodoc


class _HomeData implements HomeData {
  const _HomeData({required this.partnerName, required this.partnerInitial, required this.myName, required this.myInitial, this.partnerLastActive, this.countdown, required  List<ShoppingList> activeLists, required this.monthSpend, required  List<Event> upcoming, required this.currency,  List<PartnerActivity> activity = const <PartnerActivity>[]}): _activeLists = activeLists,_upcoming = upcoming,_activity = activity;
  

@override final  String partnerName;
@override final  String partnerInitial;
@override final  String myName;
@override final  String myInitial;
@override final  DateTime? partnerLastActive;
@override final  Event? countdown;
 final  List<ShoppingList> _activeLists;
@override List<ShoppingList> get activeLists {
  if (_activeLists is EqualUnmodifiableListView) return _activeLists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activeLists);
}

@override final  MonthSummary monthSpend;
 final  List<Event> _upcoming;
@override List<Event> get upcoming {
  if (_upcoming is EqualUnmodifiableListView) return _upcoming;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upcoming);
}

@override final  String currency;
 final  List<PartnerActivity> _activity;
@override@JsonKey() List<PartnerActivity> get activity {
  if (_activity is EqualUnmodifiableListView) return _activity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activity);
}


/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataCopyWith<_HomeData> get copyWith => __$HomeDataCopyWithImpl<_HomeData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeData&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.partnerInitial, partnerInitial) || other.partnerInitial == partnerInitial)&&(identical(other.myName, myName) || other.myName == myName)&&(identical(other.myInitial, myInitial) || other.myInitial == myInitial)&&(identical(other.partnerLastActive, partnerLastActive) || other.partnerLastActive == partnerLastActive)&&(identical(other.countdown, countdown) || other.countdown == countdown)&&const DeepCollectionEquality().equals(other.activeLists, _activeLists)&&(identical(other.monthSpend, monthSpend) || other.monthSpend == monthSpend)&&const DeepCollectionEquality().equals(other.upcoming, _upcoming)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.activity, _activity));
}


@override
int get hashCode {
    return Object.hash(runtimeType,partnerName,partnerInitial,myName,myInitial,partnerLastActive,countdown,const DeepCollectionEquality().hash(_activeLists),monthSpend,const DeepCollectionEquality().hash(_upcoming),currency,const DeepCollectionEquality().hash(_activity));
}

@override
String toString() {
    return 'HomeData(partnerName: $partnerName, partnerInitial: $partnerInitial, myName: $myName, myInitial: $myInitial, partnerLastActive: $partnerLastActive, countdown: $countdown, activeLists: $activeLists, monthSpend: $monthSpend, upcoming: $upcoming, currency: $currency, activity: $activity)';
}


}

/// @nodoc
abstract mixin class _$HomeDataCopyWith<$Res> implements $HomeDataCopyWith<$Res> {
  factory _$HomeDataCopyWith(_HomeData value, $Res Function(_HomeData) _then) = __$HomeDataCopyWithImpl;
@override @useResult
$Res call({
 String partnerName, String partnerInitial, String myName, String myInitial, DateTime? partnerLastActive, Event? countdown, List<ShoppingList> activeLists, MonthSummary monthSpend, List<Event> upcoming, String currency, List<PartnerActivity> activity
});


@override $EventCopyWith<$Res>? get countdown;@override $MonthSummaryCopyWith<$Res> get monthSpend;

}
/// @nodoc
class __$HomeDataCopyWithImpl<$Res>
    implements _$HomeDataCopyWith<$Res> {
  __$HomeDataCopyWithImpl(this._self, this._then);

  final _HomeData _self;
  final $Res Function(_HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partnerName = null,Object? partnerInitial = null,Object? myName = null,Object? myInitial = null,Object? partnerLastActive = freezed,Object? countdown = freezed,Object? activeLists = null,Object? monthSpend = null,Object? upcoming = null,Object? currency = null,Object? activity = null,}) {
  return _then(_HomeData(
partnerName: null == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String,partnerInitial: null == partnerInitial ? _self.partnerInitial : partnerInitial // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,myInitial: null == myInitial ? _self.myInitial : myInitial // ignore: cast_nullable_to_non_nullable
as String,partnerLastActive: freezed == partnerLastActive ? _self.partnerLastActive : partnerLastActive // ignore: cast_nullable_to_non_nullable
as DateTime?,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Event?,activeLists: null == activeLists ? _self._activeLists : activeLists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,monthSpend: null == monthSpend ? _self.monthSpend : monthSpend // ignore: cast_nullable_to_non_nullable
as MonthSummary,upcoming: null == upcoming ? _self._upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<Event>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,activity: null == activity ? _self._activity : activity // ignore: cast_nullable_to_non_nullable
as List<PartnerActivity>,
  ));
}

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventCopyWith<$Res>? get countdown {
    if (_self.countdown == null) {
    return null;
  }

  return $EventCopyWith<$Res>(_self.countdown!, (value) {
    return _then(_self.copyWith(countdown: value));
  });
}/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<$Res> get monthSpend {
  
  return $MonthSummaryCopyWith<$Res>(_self.monthSpend, (value) {
    return _then(_self.copyWith(monthSpend: value));
  });
}
}

// dart format on
