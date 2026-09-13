// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'month_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MonthSummary {

 DateTime get month; int get spend; int get income; int get settleUp; int get rawDifference;
/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<MonthSummary> get copyWith => _$MonthSummaryCopyWithImpl<MonthSummary>(this as MonthSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthSummary&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.spend, _this.spend) || other.spend == _this.spend)&&(identical(other.income, _this.income) || other.income == _this.income)&&(identical(other.settleUp, _this.settleUp) || other.settleUp == _this.settleUp)&&(identical(other.rawDifference, _this.rawDifference) || other.rawDifference == _this.rawDifference));
}


@override
int get hashCode {
  final _this = this as MonthSummary;
  return Object.hash(runtimeType,_this.month,_this.spend,_this.income,_this.settleUp,_this.rawDifference);
}

@override
String toString() {
  final _this = this as MonthSummary;
  return 'MonthSummary(month: ${_this.month}, spend: ${_this.spend}, income: ${_this.income}, settleUp: ${_this.settleUp}, rawDifference: ${_this.rawDifference})';
}


}

/// @nodoc
abstract mixin class $MonthSummaryCopyWith<$Res>  {
  factory $MonthSummaryCopyWith(MonthSummary value, $Res Function(MonthSummary) _then) = _$MonthSummaryCopyWithImpl;
@useResult
$Res call({
 DateTime month, int spend, int income, int settleUp, int rawDifference
});




}
/// @nodoc
class _$MonthSummaryCopyWithImpl<$Res>
    implements $MonthSummaryCopyWith<$Res> {
  _$MonthSummaryCopyWithImpl(this._self, this._then);

  final MonthSummary _self;
  final $Res Function(MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? spend = null,Object? income = null,Object? settleUp = null,Object? rawDifference = null,}) {
  return _then(MonthSummary(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,spend: null == spend ? _self.spend : spend // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,settleUp: null == settleUp ? _self.settleUp : settleUp // ignore: cast_nullable_to_non_nullable
as int,rawDifference: null == rawDifference ? _self.rawDifference : rawDifference // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthSummary].
extension MonthSummaryPatterns on MonthSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthSummary value)  $default,){
final _that = this;
switch (_that) {
case _MonthSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime month,  int spend,  int income,  int settleUp,  int rawDifference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.month,_that.spend,_that.income,_that.settleUp,_that.rawDifference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime month,  int spend,  int income,  int settleUp,  int rawDifference)  $default,) {final _that = this;
switch (_that) {
case _MonthSummary():
return $default(_that.month,_that.spend,_that.income,_that.settleUp,_that.rawDifference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime month,  int spend,  int income,  int settleUp,  int rawDifference)?  $default,) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.month,_that.spend,_that.income,_that.settleUp,_that.rawDifference);case _:
  return null;

}
}

}

/// @nodoc


class _MonthSummary implements MonthSummary {
  const _MonthSummary({required this.month, required this.spend, required this.income, required this.settleUp, required this.rawDifference});
  

@override final  DateTime month;
@override final  int spend;
@override final  int income;
@override final  int settleUp;
@override final  int rawDifference;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthSummaryCopyWith<_MonthSummary> get copyWith => __$MonthSummaryCopyWithImpl<_MonthSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthSummary&&(identical(other.month, month) || other.month == month)&&(identical(other.spend, spend) || other.spend == spend)&&(identical(other.income, income) || other.income == income)&&(identical(other.settleUp, settleUp) || other.settleUp == settleUp)&&(identical(other.rawDifference, rawDifference) || other.rawDifference == rawDifference));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,spend,income,settleUp,rawDifference);
}

@override
String toString() {
    return 'MonthSummary(month: $month, spend: $spend, income: $income, settleUp: $settleUp, rawDifference: $rawDifference)';
}


}

/// @nodoc
abstract mixin class _$MonthSummaryCopyWith<$Res> implements $MonthSummaryCopyWith<$Res> {
  factory _$MonthSummaryCopyWith(_MonthSummary value, $Res Function(_MonthSummary) _then) = __$MonthSummaryCopyWithImpl;
@override @useResult
$Res call({
 DateTime month, int spend, int income, int settleUp, int rawDifference
});




}
/// @nodoc
class __$MonthSummaryCopyWithImpl<$Res>
    implements _$MonthSummaryCopyWith<$Res> {
  __$MonthSummaryCopyWithImpl(this._self, this._then);

  final _MonthSummary _self;
  final $Res Function(_MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? spend = null,Object? income = null,Object? settleUp = null,Object? rawDifference = null,}) {
  return _then(_MonthSummary(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,spend: null == spend ? _self.spend : spend // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,settleUp: null == settleUp ? _self.settleUp : settleUp // ignore: cast_nullable_to_non_nullable
as int,rawDifference: null == rawDifference ? _self.rawDifference : rawDifference // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
