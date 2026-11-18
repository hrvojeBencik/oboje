// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paywall_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaywallState {

/// Still asking the store for its plans.
 bool get loading;/// Whether purchasing works in this build; false shows "Coming soon".
 bool get available; List<PlusOffering> get offerings;/// The chosen plan's product id; yearly is preselected.
 String get selected;/// A purchase or restore is in flight.
 bool get busy; PaywallNotice? get notice;/// A purchase succeeded; the sheet closes.
 bool get purchased;
/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaywallStateCopyWith<PaywallState> get copyWith => _$PaywallStateCopyWithImpl<PaywallState>(this as PaywallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaywallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.available, _this.available) || other.available == _this.available)&&const DeepCollectionEquality().equals(other.offerings, _this.offerings)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.purchased, _this.purchased) || other.purchased == _this.purchased));
}


@override
int get hashCode {
  final _this = this as PaywallState;
  return Object.hash(runtimeType,_this.loading,_this.available,const DeepCollectionEquality().hash(_this.offerings),_this.selected,_this.busy,_this.notice,_this.purchased);
}

@override
String toString() {
  final _this = this as PaywallState;
  return 'PaywallState(loading: ${_this.loading}, available: ${_this.available}, offerings: ${_this.offerings}, selected: ${_this.selected}, busy: ${_this.busy}, notice: ${_this.notice}, purchased: ${_this.purchased})';
}


}

/// @nodoc
abstract mixin class $PaywallStateCopyWith<$Res>  {
  factory $PaywallStateCopyWith(PaywallState value, $Res Function(PaywallState) _then) = _$PaywallStateCopyWithImpl;
@useResult
$Res call({
 bool loading, bool available, List<PlusOffering> offerings, String selected, bool busy, PaywallNotice? notice, bool purchased
});




}
/// @nodoc
class _$PaywallStateCopyWithImpl<$Res>
    implements $PaywallStateCopyWith<$Res> {
  _$PaywallStateCopyWithImpl(this._self, this._then);

  final PaywallState _self;
  final $Res Function(PaywallState) _then;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? available = null,Object? offerings = null,Object? selected = null,Object? busy = null,Object? notice = freezed,Object? purchased = null,}) {
  return _then(PaywallState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,offerings: null == offerings ? _self.offerings : offerings // ignore: cast_nullable_to_non_nullable
as List<PlusOffering>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as PaywallNotice?,purchased: null == purchased ? _self.purchased : purchased // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaywallState].
extension PaywallStatePatterns on PaywallState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaywallState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaywallState value)  $default,){
final _that = this;
switch (_that) {
case _PaywallState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaywallState value)?  $default,){
final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  bool available,  List<PlusOffering> offerings,  String selected,  bool busy,  PaywallNotice? notice,  bool purchased)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
return $default(_that.loading,_that.available,_that.offerings,_that.selected,_that.busy,_that.notice,_that.purchased);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  bool available,  List<PlusOffering> offerings,  String selected,  bool busy,  PaywallNotice? notice,  bool purchased)  $default,) {final _that = this;
switch (_that) {
case _PaywallState():
return $default(_that.loading,_that.available,_that.offerings,_that.selected,_that.busy,_that.notice,_that.purchased);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  bool available,  List<PlusOffering> offerings,  String selected,  bool busy,  PaywallNotice? notice,  bool purchased)?  $default,) {final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
return $default(_that.loading,_that.available,_that.offerings,_that.selected,_that.busy,_that.notice,_that.purchased);case _:
  return null;

}
}

}

/// @nodoc


class _PaywallState implements PaywallState {
  const _PaywallState({this.loading = true, this.available = false,  List<PlusOffering> offerings = const <PlusOffering>[], this.selected = PlusProducts.yearly, this.busy = false, this.notice, this.purchased = false}): _offerings = offerings;
  

/// Still asking the store for its plans.
@override@JsonKey() final  bool loading;
/// Whether purchasing works in this build; false shows "Coming soon".
@override@JsonKey() final  bool available;
 final  List<PlusOffering> _offerings;
@override@JsonKey() List<PlusOffering> get offerings {
  if (_offerings is EqualUnmodifiableListView) return _offerings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offerings);
}

/// The chosen plan's product id; yearly is preselected.
@override@JsonKey() final  String selected;
/// A purchase or restore is in flight.
@override@JsonKey() final  bool busy;
@override final  PaywallNotice? notice;
/// A purchase succeeded; the sheet closes.
@override@JsonKey() final  bool purchased;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaywallStateCopyWith<_PaywallState> get copyWith => __$PaywallStateCopyWithImpl<_PaywallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaywallState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.available, available) || other.available == available)&&const DeepCollectionEquality().equals(other.offerings, _offerings)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.purchased, purchased) || other.purchased == purchased));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,available,const DeepCollectionEquality().hash(_offerings),selected,busy,notice,purchased);
}

@override
String toString() {
    return 'PaywallState(loading: $loading, available: $available, offerings: $offerings, selected: $selected, busy: $busy, notice: $notice, purchased: $purchased)';
}


}

/// @nodoc
abstract mixin class _$PaywallStateCopyWith<$Res> implements $PaywallStateCopyWith<$Res> {
  factory _$PaywallStateCopyWith(_PaywallState value, $Res Function(_PaywallState) _then) = __$PaywallStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, bool available, List<PlusOffering> offerings, String selected, bool busy, PaywallNotice? notice, bool purchased
});




}
/// @nodoc
class __$PaywallStateCopyWithImpl<$Res>
    implements _$PaywallStateCopyWith<$Res> {
  __$PaywallStateCopyWithImpl(this._self, this._then);

  final _PaywallState _self;
  final $Res Function(_PaywallState) _then;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? available = null,Object? offerings = null,Object? selected = null,Object? busy = null,Object? notice = freezed,Object? purchased = null,}) {
  return _then(_PaywallState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,offerings: null == offerings ? _self._offerings : offerings // ignore: cast_nullable_to_non_nullable
as List<PlusOffering>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as PaywallNotice?,purchased: null == purchased ? _self.purchased : purchased // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
